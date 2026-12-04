import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:move_sketch/data/repositories/session/offline_session_repository_local.dart';
import 'package:move_sketch/data/services/local/database/app_database.dart';
import 'package:move_sketch/data/services/local/offline_session_service.dart';
import 'package:move_sketch/domain/models/enums/activity_type.dart';
import 'package:move_sketch/domain/models/enums/sync_status.dart';
import 'package:move_sketch/domain/models/fixed/sketch_composition.dart';
import 'package:move_sketch/domain/models/session/location_point.dart';
import 'package:move_sketch/domain/models/session/pending_session_task.dart';
import 'package:move_sketch/domain/models/session/session_result.dart';
import 'package:move_sketch/utils/exceptions.dart';
import 'package:move_sketch/utils/result.dart';

class MockOfflineSessionService extends Mock implements OfflineSessionService {}

void main() {
  late MockOfflineSessionService mockOfflineSessionService;
  late OfflineSessionRepositoryLocal repository;

  final baseTime = DateTime.utc(2026, 4, 1, 10, 0, 0);

  SessionResult buildSessionResult({String id = 'session-1'}) {
    final point = LocationPoint(
      latitude: 37.5,
      longitude: 127.0,
      timestamp: baseTime,
    );
    return SessionResult(
      id: id,
      userId: 'user-1',
      activityType: ActivityType.jogging,
      startedAt: baseTime,
      endedAt: baseTime.add(const Duration(minutes: 15)),
      elapsedDuration: const Duration(minutes: 15),
      distanceInMeters: 1500.0,
      caloriesBurned: 120,
      startLocation: point,
      waypoint: point,
      endLocation: point,
      sketchComposition: const SketchComposition(parts: {}),
      missions: const [],
      createdAt: baseTime.add(const Duration(minutes: 15)),
      isShared: false,
    );
  }

  String buildSessionResultJson({String id = 'session-1'}) {
    final pointJson = {
      'latitude': 37.5,
      'longitude': 127.0,
      'timestamp': baseTime.toIso8601String(),
    };
    return jsonEncode({
      'id': id,
      'userId': 'user-1',
      'activityType': ActivityType.jogging.name,
      'startedAt': baseTime.toIso8601String(),
      'endedAt': baseTime.add(const Duration(minutes: 15)).toIso8601String(),
      'elapsedSeconds': 900,
      'movingSeconds': 900,
      'distanceInMeters': 1500.0,
      'caloriesBurned': 120,
      'startLocation': pointJson,
      'waypoint': pointJson,
      'endLocation': pointJson,
      'sketchComposition': const SketchComposition(parts: {}).toMap(),
      'missions': const [],
      'createdAt': baseTime.add(const Duration(minutes: 15)).toIso8601String(),
      'isShared': false,
    });
  }

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(buildSessionResult());
    registerFallbackValue(SyncStatus.syncFailed);
  });

  setUp(() {
    mockOfflineSessionService = MockOfflineSessionService();
    repository = OfflineSessionRepositoryLocal(
      offlineSessionService: mockOfflineSessionService,
    );
  });

  group('enqueuePendingSession', () {
    test('스케치 이미지 파일 저장 후 반환된 경로로 오프라인 큐에 세션을 적재한다', () async {
      final sessionResult = buildSessionResult();
      final bytes = Uint8List.fromList([1, 2, 3, 4]);

      when(
        () => mockOfflineSessionService.saveSketchImage(
          sessionId: 'session-1',
          bytes: bytes,
        ),
      ).thenAnswer((_) async => '/tmp/offline_sketches/session-1.png');
      when(
        () => mockOfflineSessionService.enqueueSession(
          sessionResult: sessionResult,
          sketchImagePath: '/tmp/offline_sketches/session-1.png',
          syncStatus: SyncStatus.localOnly,
        ),
      ).thenAnswer((_) async {});

      final result = await repository.enqueuePendingSession(
        sessionResult: sessionResult,
        sketchBytes: bytes,
        syncStatus: SyncStatus.localOnly,
      );

      expect(result, isA<Ok<void>>());
      verifyInOrder([
        () => mockOfflineSessionService.saveSketchImage(
          sessionId: 'session-1',
          bytes: bytes,
        ),
        () => mockOfflineSessionService.enqueueSession(
          sessionResult: sessionResult,
          sketchImagePath: '/tmp/offline_sketches/session-1.png',
          syncStatus: SyncStatus.localOnly,
        ),
      ]);
    });

    test('저장 중 예외가 발생하면 DatabaseException을 반환한다', () async {
      when(
        () => mockOfflineSessionService.saveSketchImage(
          sessionId: any(named: 'sessionId'),
          bytes: any(named: 'bytes'),
        ),
      ).thenThrow(Exception('disk full'));

      final result = await repository.enqueuePendingSession(
        sessionResult: buildSessionResult(),
        sketchBytes: Uint8List.fromList([1, 2, 3]),
      );

      switch (result) {
        case Ok<void>():
          fail('예상치 못한 Ok 결과');
        case Error<void>(:final error):
          expect(error, isA<DatabaseException>());
      }
    });
  });

  group('getPendingSessions', () {
    test('유효한 이미지 바이트가 있는 항목만 PendingSessionTask로 복원하고 유실 항목은 건너뛴다', () async {
      final validRow = OfflineSessionQueueTableData(
        id: 'session-valid',
        userId: 'user-1',
        sessionResultJson: buildSessionResultJson(id: 'session-valid'),
        sketchImagePath: '/tmp/valid.png',
        createdAt: baseTime,
        syncStatus: SyncStatus.syncFailed,
        retryCount: 2,
        lastAttemptedAt: baseTime.add(const Duration(minutes: 5)),
        errorMessage: 'timeout',
      );
      final missingImageRow = OfflineSessionQueueTableData(
        id: 'session-missing',
        userId: 'user-1',
        sessionResultJson: buildSessionResultJson(id: 'session-missing'),
        sketchImagePath: '/tmp/missing.png',
        createdAt: baseTime,
        syncStatus: SyncStatus.syncFailed,
        retryCount: 0,
      );
      final emptyImageRow = OfflineSessionQueueTableData(
        id: 'session-empty',
        userId: 'user-1',
        sessionResultJson: buildSessionResultJson(id: 'session-empty'),
        sketchImagePath: '/tmp/empty.png',
        createdAt: baseTime,
        syncStatus: SyncStatus.localOnly,
        retryCount: 1,
      );

      when(
        () => mockOfflineSessionService.getPendingSessions('user-1'),
      ).thenAnswer((_) async => [validRow, missingImageRow, emptyImageRow]);
      when(
        () => mockOfflineSessionService.readSketchImage('/tmp/valid.png'),
      ).thenAnswer((_) async => Uint8List.fromList([10, 20, 30]));
      when(
        () => mockOfflineSessionService.readSketchImage('/tmp/missing.png'),
      ).thenAnswer((_) async => null);
      when(
        () => mockOfflineSessionService.readSketchImage('/tmp/empty.png'),
      ).thenAnswer((_) async => Uint8List(0));

      final result = await repository.getPendingSessions('user-1');

      switch (result) {
        case Ok<List<PendingSessionTask>>(:final value):
          expect(value, hasLength(1));
          final task = value.first;
          expect(task.sessionResult.id, 'session-valid');
          expect(task.sketchBytes, Uint8List.fromList([10, 20, 30]));
          expect(task.retryCount, 2);
          expect(task.syncStatus, SyncStatus.syncFailed);
          expect(task.errorMessage, 'timeout');
        case Error<List<PendingSessionTask>>():
          fail('예상치 못한 Error 결과');
      }
    });

    test('JSON 파싱 또는 서비스 조회 중 예외가 발생하면 DatabaseException을 반환한다', () async {
      final brokenRow = OfflineSessionQueueTableData(
        id: 'session-broken',
        userId: 'user-1',
        sessionResultJson: '{invalid-json',
        sketchImagePath: '/tmp/broken.png',
        createdAt: baseTime,
        syncStatus: SyncStatus.syncFailed,
        retryCount: 0,
      );

      when(
        () => mockOfflineSessionService.getPendingSessions('user-1'),
      ).thenAnswer((_) async => [brokenRow]);
      when(
        () => mockOfflineSessionService.readSketchImage('/tmp/broken.png'),
      ).thenAnswer((_) async => Uint8List.fromList([1, 2]));

      final result = await repository.getPendingSessions('user-1');

      switch (result) {
        case Ok<List<PendingSessionTask>>():
          fail('예상치 못한 Ok 결과');
        case Error<List<PendingSessionTask>>(:final error):
          expect(error, isA<DatabaseException>());
      }
    });
  });

  group('updateSyncStatus & deletePendingSession & watchPendingCount', () {
    test(
      'updateSyncStatus는 서비스에 모든 파라미터를 전달하고 실패 시 DatabaseException을 반환한다',
      () async {
        final attemptTime = baseTime.add(const Duration(minutes: 10));
        when(
          () => mockOfflineSessionService.updateSyncStatus(
            sessionId: 'session-1',
            status: SyncStatus.syncFailed,
            lastAttemptedAt: attemptTime,
            errorMessage: 'network error',
            incrementRetry: true,
          ),
        ).thenAnswer((_) async {});

        final okResult = await repository.updateSyncStatus(
          sessionId: 'session-1',
          status: SyncStatus.syncFailed,
          lastAttemptedAt: attemptTime,
          errorMessage: 'network error',
          incrementRetry: true,
        );
        expect(okResult, isA<Ok<void>>());

        when(
          () => mockOfflineSessionService.updateSyncStatus(
            sessionId: any(named: 'sessionId'),
            status: any(named: 'status'),
            lastAttemptedAt: any(named: 'lastAttemptedAt'),
            errorMessage: any(named: 'errorMessage'),
            incrementRetry: any(named: 'incrementRetry'),
          ),
        ).thenThrow(Exception('db error'));

        final errorResult = await repository.updateSyncStatus(
          sessionId: 'session-1',
          status: SyncStatus.synced,
        );
        switch (errorResult) {
          case Ok<void>():
            fail('예상치 못한 Ok 결과');
          case Error<void>(:final error):
            expect(error, isA<DatabaseException>());
        }
      },
    );

    test(
      'deletePendingSession은 삭제 성공 시 Ok를, 예외 시 DatabaseException을 반환한다',
      () async {
        when(
          () => mockOfflineSessionService.deleteSession('session-1'),
        ).thenAnswer((_) async {});

        expect(
          await repository.deletePendingSession('session-1'),
          isA<Ok<void>>(),
        );

        when(
          () => mockOfflineSessionService.deleteSession('session-1'),
        ).thenThrow(Exception('delete error'));

        final errorResult = await repository.deletePendingSession('session-1');
        switch (errorResult) {
          case Ok<void>():
            fail('예상치 못한 Ok 결과');
          case Error<void>(:final error):
            expect(error, isA<DatabaseException>());
        }
      },
    );

    test('watchPendingCount는 서비스의 스트림을 그대로 전달한다', () {
      when(
        () => mockOfflineSessionService.watchPendingCount('user-1'),
      ).thenAnswer((_) => Stream.fromIterable([0, 2, 1]));

      expectLater(
        repository.watchPendingCount('user-1'),
        emitsInOrder([0, 2, 1]),
      );
    });
  });
}
