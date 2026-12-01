import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:move_sketch/data/repositories/network/network_connectivity_repository.dart';
import 'package:move_sketch/data/repositories/session/offline_session_repository.dart';
import 'package:move_sketch/data/repositories/session/session_repository.dart';
import 'package:move_sketch/data/repositories/session_result/session_result_repository.dart';
import 'package:move_sketch/domain/models/enums/activity_type.dart';
import 'package:move_sketch/domain/models/enums/sync_status.dart';
import 'package:move_sketch/domain/models/fixed/sketch_composition.dart';
import 'package:move_sketch/domain/models/session/location_point.dart';
import 'package:move_sketch/domain/models/session/pending_session_task.dart';
import 'package:move_sketch/domain/models/session/session_result.dart';
import 'package:move_sketch/domain/use_cases/session/sync_pending_sessions_use_case.dart';
import 'package:move_sketch/utils/exceptions.dart';
import 'package:move_sketch/utils/result.dart';

class _MockOfflineSessionRepository extends Mock
    implements OfflineSessionRepository {}

class _MockSessionResultRepository extends Mock
    implements SessionResultRepository {}

class _MockSessionRepository extends Mock implements SessionRepository {}

class _MockNetworkConnectivityRepository extends Mock
    implements NetworkConnectivityRepository {}

void main() {
  late _MockOfflineSessionRepository offlineSessionRepository;
  late _MockSessionResultRepository sessionResultRepository;
  late _MockSessionRepository sessionRepository;
  late _MockNetworkConnectivityRepository networkConnectivityRepository;
  late SyncPendingSessionsUseCase useCase;

  final baseTime = DateTime(2026, 6, 1, 9, 0);
  final point = LocationPoint(
    latitude: 37.5665,
    longitude: 126.9780,
    timestamp: baseTime,
  );

  PendingSessionTask makeTask(String sessionId) {
    final result = SessionResult(
      id: sessionId,
      userId: 'user-1',
      activityType: ActivityType.jogging,
      startedAt: baseTime,
      endedAt: baseTime.add(const Duration(minutes: 10)),
      elapsedDuration: const Duration(minutes: 10),
      movingDuration: const Duration(minutes: 9),
      distanceInMeters: 1500,
      caloriesBurned: 90,
      startLocation: point,
      waypoint: point,
      endLocation: point,
      sketchComposition: const SketchComposition(parts: {}),
      missions: const [],
      isShared: false,
      createdAt: baseTime.add(const Duration(minutes: 10)),
    );
    return PendingSessionTask(
      sessionResult: result,
      sketchBytes: Uint8List.fromList([1, 2, 3]),
      syncStatus: SyncStatus.syncFailed,
      createdAt: baseTime.add(const Duration(minutes: 10)),
    );
  }

  setUpAll(() {
    registerFallbackValue(makeTask('fallback').sessionResult);
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(SyncStatus.syncing);
  });

  setUp(() {
    offlineSessionRepository = _MockOfflineSessionRepository();
    sessionResultRepository = _MockSessionResultRepository();
    sessionRepository = _MockSessionRepository();
    networkConnectivityRepository = _MockNetworkConnectivityRepository();

    useCase = SyncPendingSessionsUseCase(
      offlineSessionRepository: offlineSessionRepository,
      sessionResultRepository: sessionResultRepository,
      sessionRepository: sessionRepository,
      networkConnectivityRepository: networkConnectivityRepository,
    );
  });

  group('SyncPendingSessionsUseCase', () {
    test('네트워크가 오프라인이면 동기화를 수행하지 않고 0을 반환한다', () async {
      when(
        () => networkConnectivityRepository.isConnected(),
      ).thenAnswer((_) async => false);

      final result = await useCase.execute('user-1');

      switch (result) {
        case Ok(:final value):
          expect(value, 0);
        case Error():
          fail('Ok(0)이어야 합니다.');
      }
      verifyZeroInteractions(offlineSessionRepository);
    });

    test('대기 중인 세션이 없으면 0을 반환한다', () async {
      when(
        () => networkConnectivityRepository.isConnected(),
      ).thenAnswer((_) async => true);
      when(
        () => offlineSessionRepository.getPendingSessions('user-1'),
      ).thenAnswer((_) async => const Result.ok([]));

      final result = await useCase.execute('user-1');

      switch (result) {
        case Ok(:final value):
          expect(value, 0);
        case Error():
          fail('Ok(0)이어야 합니다.');
      }
      verifyZeroInteractions(sessionResultRepository);
    });

    test(
      '대기 작업 중 일부만 성공하면 성공 건만 삭제·폐기하고 실패 건은 syncFailed로 갱신한 뒤 성공 건수를 반환한다',
      () async {
        final task1 = makeTask('s-1');
        final task2 = makeTask('s-2');

        when(
          () => networkConnectivityRepository.isConnected(),
        ).thenAnswer((_) async => true);
        when(
          () => offlineSessionRepository.getPendingSessions('user-1'),
        ).thenAnswer((_) async => Result.ok([task1, task2]));
        when(
          () => offlineSessionRepository.updateSyncStatus(
            sessionId: any(named: 'sessionId'),
            status: any(named: 'status'),
            lastAttemptedAt: any(named: 'lastAttemptedAt'),
            errorMessage: any(named: 'errorMessage'),
            incrementRetry: any(named: 'incrementRetry'),
          ),
        ).thenAnswer((_) async => const Result.ok(null));

        when(
          () => sessionResultRepository.saveResult(
            result: task1.sessionResult,
            sketchBytes: task1.sketchBytes,
          ),
        ).thenAnswer((_) async => Result.ok(task1.sessionResult));
        when(
          () => sessionResultRepository.saveResult(
            result: task2.sessionResult,
            sketchBytes: task2.sketchBytes,
          ),
        ).thenAnswer(
          (_) async => const Result.error(NetworkException('전송 실패')),
        );

        when(
          () => offlineSessionRepository.deletePendingSession('s-1'),
        ).thenAnswer((_) async => const Result.ok(null));
        when(
          () => sessionRepository.discardSession('s-1'),
        ).thenAnswer((_) async => const Result.ok(null));

        final result = await useCase.execute('user-1');

        switch (result) {
          case Ok(:final value):
            expect(value, 1);
          case Error():
            fail('Ok(1)이어야 합니다.');
        }

        verify(
          () => offlineSessionRepository.deletePendingSession('s-1'),
        ).called(1);
        verify(() => sessionRepository.discardSession('s-1')).called(1);
        verifyNever(() => offlineSessionRepository.deletePendingSession('s-2'));
        verify(
          () => offlineSessionRepository.updateSyncStatus(
            sessionId: 's-2',
            status: SyncStatus.syncFailed,
            lastAttemptedAt: any(named: 'lastAttemptedAt'),
            errorMessage: any(named: 'errorMessage'),
            incrementRetry: true,
          ),
        ).called(1);
      },
    );

    test('이미 동기화가 진행 중일 때 중복 호출되면 즉시 0을 반환한다', () async {
      final completer = Completer<Result<List<PendingSessionTask>>>();
      when(
        () => networkConnectivityRepository.isConnected(),
      ).thenAnswer((_) async => true);
      when(
        () => offlineSessionRepository.getPendingSessions('user-1'),
      ).thenAnswer((_) => completer.future);

      final firstCall = useCase.execute('user-1');
      await Future<void>.delayed(Duration.zero);

      final secondResult = await useCase.execute('user-1');
      switch (secondResult) {
        case Ok(:final value):
          expect(value, 0);
        case Error():
          fail('중복 호출은 Ok(0)이어야 합니다.');
      }

      completer.complete(const Result.ok([]));
      await firstCall;
    });
  });
}
