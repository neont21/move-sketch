import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:move_sketch/data/repositories/exploration/exploration_repository.dart';
import 'package:move_sketch/data/repositories/session/offline_session_repository.dart';
import 'package:move_sketch/data/repositories/session/session_repository.dart';
import 'package:move_sketch/data/repositories/session_result/session_result_repository.dart';
import 'package:move_sketch/domain/models/enums/activity_type.dart';
import 'package:move_sketch/domain/models/enums/session_status.dart';
import 'package:move_sketch/domain/models/enums/sync_status.dart';
import 'package:move_sketch/domain/models/fixed/sketch_composition.dart';
import 'package:move_sketch/domain/models/session/location_point.dart';
import 'package:move_sketch/domain/models/session/session_result.dart';
import 'package:move_sketch/domain/models/session/tracking_session.dart';
import 'package:move_sketch/domain/use_cases/session/complete_session_use_case.dart';
import 'package:move_sketch/utils/exceptions.dart';
import 'package:move_sketch/utils/result.dart';

class _MockSessionRepository extends Mock implements SessionRepository {}

class _MockSessionResultRepository extends Mock
    implements SessionResultRepository {}

class _MockOfflineSessionRepository extends Mock
    implements OfflineSessionRepository {}

class _MockExplorationRepository extends Mock
    implements ExplorationRepository {}

void main() {
  late _MockSessionRepository sessionRepository;
  late _MockSessionResultRepository sessionResultRepository;
  late _MockOfflineSessionRepository offlineSessionRepository;
  late _MockExplorationRepository explorationRepository;
  late CompleteSessionUseCase useCase;

  final baseTime = DateTime(2026, 6, 1, 9, 0);
  const emptyComposition = SketchComposition(parts: {});
  final validBytes = Uint8List.fromList([1, 2, 3, 4]);

  final samplePoint = LocationPoint(
    latitude: 37.5665,
    longitude: 126.9780,
    timestamp: baseTime,
  );

  final sampleSession = TrackingSession(
    id: 'session-1',
    userId: 'user-1',
    activityType: ActivityType.jogging,
    startedAt: baseTime,
    status: SessionStatus.active,
    pathPoints: [samplePoint],
  );

  final sampleResult = SessionResult(
    id: 'session-1',
    userId: 'user-1',
    activityType: ActivityType.jogging,
    startedAt: baseTime,
    endedAt: baseTime.add(const Duration(minutes: 10)),
    elapsedDuration: const Duration(minutes: 10),
    movingDuration: const Duration(minutes: 9),
    distanceInMeters: 1500,
    caloriesBurned: 90,
    startLocation: samplePoint,
    waypoint: samplePoint,
    endLocation: samplePoint,
    sketchComposition: emptyComposition,
    missions: const [],
    isShared: false,
    createdAt: baseTime.add(const Duration(minutes: 10)),
  );

  setUpAll(() {
    registerFallbackValue(emptyComposition);
    registerFallbackValue(sampleResult);
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(SyncStatus.syncing);
  });

  setUp(() {
    sessionRepository = _MockSessionRepository();
    sessionResultRepository = _MockSessionResultRepository();
    offlineSessionRepository = _MockOfflineSessionRepository();
    explorationRepository = _MockExplorationRepository();

    useCase = CompleteSessionUseCase(
      sessionRepository: sessionRepository,
      sessionResultRepository: sessionResultRepository,
      offlineSessionRepository: offlineSessionRepository,
      explorationRepository: explorationRepository,
    );
  });

  group('CompleteSessionUseCase', () {
    test(
      'sketchBytes가 비어 있으면 ValidationException을 반환하고 저장소를 호출하지 않는다',
      () async {
        final result = await useCase.execute(
          sessionId: 'session-1',
          sketchComposition: emptyComposition,
          sketchBytes: Uint8List(0),
        );

        switch (result) {
          case Ok():
            fail('Error 분기여야 합니다.');
          case Error(:final error):
            expect(error, isA<ValidationException>());
        }
        verifyZeroInteractions(sessionRepository);
      },
    );

    test('로컬 completeSession이 실패하면 오류를 전파하고 원격 저장을 시도하지 않는다', () async {
      when(
        () => sessionRepository.getSession('session-1'),
      ).thenAnswer((_) async => Result.ok(sampleSession));
      when(
        () => sessionRepository.completeSession(
          sessionId: 'session-1',
          sketchComposition: emptyComposition,
          routePolyline: any(named: 'routePolyline'),
        ),
      ).thenAnswer(
        (_) async => const Result.error(DatabaseException('로컬 저장 실패')),
      );

      final result = await useCase.execute(
        sessionId: 'session-1',
        sketchComposition: emptyComposition,
        sketchBytes: validBytes,
      );

      switch (result) {
        case Ok():
          fail('Error 분기여야 합니다.');
        case Error(:final error):
          expect(error, isA<DatabaseException>());
      }
      verifyZeroInteractions(offlineSessionRepository);
      verifyZeroInteractions(sessionResultRepository);
    });

    test('원격 저장까지 성공하면 Geohash를 기록하고 오프라인 큐 및 활성 세션을 정리한다', () async {
      final syncedResult = sampleResult.copyWith(syncStatus: SyncStatus.synced);

      when(
        () => sessionRepository.getSession('session-1'),
      ).thenAnswer((_) async => Result.ok(sampleSession));
      when(
        () => sessionRepository.completeSession(
          sessionId: 'session-1',
          sketchComposition: emptyComposition,
          routePolyline: 'poly',
        ),
      ).thenAnswer((_) async => Result.ok(sampleResult));
      when(
        () => explorationRepository.recordVisitedGeohashes(
          userId: 'user-1',
          geohashes: any(named: 'geohashes'),
          visitedAt: any(named: 'visitedAt'),
        ),
      ).thenAnswer((_) async => const Result.ok(null));
      when(
        () => offlineSessionRepository.enqueuePendingSession(
          sessionResult: any(named: 'sessionResult'),
          sketchBytes: any(named: 'sketchBytes'),
          syncStatus: SyncStatus.syncing,
        ),
      ).thenAnswer((_) async => const Result.ok(null));
      when(
        () => sessionResultRepository.saveResult(
          result: any(named: 'result'),
          sketchBytes: any(named: 'sketchBytes'),
        ),
      ).thenAnswer((_) async => Result.ok(syncedResult));
      when(
        () => offlineSessionRepository.deletePendingSession('session-1'),
      ).thenAnswer((_) async => const Result.ok(null));
      when(
        () => sessionRepository.discardSession('session-1'),
      ).thenAnswer((_) async => const Result.ok(null));

      final result = await useCase.execute(
        sessionId: 'session-1',
        sketchComposition: emptyComposition,
        sketchBytes: validBytes,
        routePolyline: 'poly',
      );

      switch (result) {
        case Ok(:final value):
          expect(value.syncStatus, SyncStatus.synced);
        case Error():
          fail('Ok 분기여야 합니다.');
      }

      verify(
        () => explorationRepository.recordVisitedGeohashes(
          userId: 'user-1',
          geohashes: any(named: 'geohashes'),
          visitedAt: any(named: 'visitedAt'),
        ),
      ).called(1);
      verify(
        () => offlineSessionRepository.deletePendingSession('session-1'),
      ).called(1);
      verify(() => sessionRepository.discardSession('session-1')).called(1);
    });

    test('원격 저장에 실패하면 syncFailed로 갱신하고 syncFailed 상태의 Ok를 반환한다', () async {
      when(
        () => sessionRepository.getSession('session-1'),
      ).thenAnswer((_) async => Result.ok(sampleSession));
      when(
        () => sessionRepository.completeSession(
          sessionId: 'session-1',
          sketchComposition: emptyComposition,
          routePolyline: null,
        ),
      ).thenAnswer((_) async => Result.ok(sampleResult));
      when(
        () => explorationRepository.recordVisitedGeohashes(
          userId: 'user-1',
          geohashes: any(named: 'geohashes'),
          visitedAt: any(named: 'visitedAt'),
        ),
      ).thenAnswer((_) async => const Result.ok(null));
      when(
        () => offlineSessionRepository.enqueuePendingSession(
          sessionResult: any(named: 'sessionResult'),
          sketchBytes: any(named: 'sketchBytes'),
          syncStatus: SyncStatus.syncing,
        ),
      ).thenAnswer((_) async => const Result.ok(null));
      when(
        () => sessionResultRepository.saveResult(
          result: any(named: 'result'),
          sketchBytes: any(named: 'sketchBytes'),
        ),
      ).thenAnswer(
        (_) async => const Result.error(NetworkException('네트워크 오류')),
      );
      when(
        () => offlineSessionRepository.updateSyncStatus(
          sessionId: 'session-1',
          status: SyncStatus.syncFailed,
          lastAttemptedAt: any(named: 'lastAttemptedAt'),
          errorMessage: any(named: 'errorMessage'),
          incrementRetry: true,
        ),
      ).thenAnswer((_) async => const Result.ok(null));

      final result = await useCase.execute(
        sessionId: 'session-1',
        sketchComposition: emptyComposition,
        sketchBytes: validBytes,
      );

      switch (result) {
        case Ok(:final value):
          expect(value.syncStatus, SyncStatus.syncFailed);
        case Error():
          fail('오프라인 폴백으로 Ok 분기여야 합니다.');
      }

      verifyNever(() => offlineSessionRepository.deletePendingSession(any()));
      verifyNever(() => sessionRepository.discardSession(any()));
      verify(
        () => offlineSessionRepository.updateSyncStatus(
          sessionId: 'session-1',
          status: SyncStatus.syncFailed,
          lastAttemptedAt: any(named: 'lastAttemptedAt'),
          errorMessage: any(named: 'errorMessage'),
          incrementRetry: true,
        ),
      ).called(1);
    });
  });
}
