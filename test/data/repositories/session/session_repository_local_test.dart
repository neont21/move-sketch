import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:move_sketch/data/repositories/session/session_repository_local.dart';
import 'package:move_sketch/data/services/local/session_service.dart';
import 'package:move_sketch/domain/models/enums/activity_type.dart';
import 'package:move_sketch/domain/models/enums/mission_axis.dart';
import 'package:move_sketch/domain/models/enums/session_status.dart';
import 'package:move_sketch/domain/models/fixed/sketch_composition.dart';
import 'package:move_sketch/domain/models/session/location_point.dart';
import 'package:move_sketch/domain/models/session/mission_instance.dart';
import 'package:move_sketch/domain/models/session/session_result.dart';
import 'package:move_sketch/domain/models/session/tracking_session.dart';
import 'package:move_sketch/utils/exceptions.dart';
import 'package:move_sketch/utils/result.dart';

class MockSessionService extends Mock implements SessionService {}

void main() {
  late MockSessionService mockSessionService;
  late SessionRepositoryLocal repository;

  final baseTime = DateTime.utc(2026, 4, 1, 9, 0, 0);

  LocationPoint buildPoint(double latitude, double longitude, int offsetSec) {
    return LocationPoint(
      latitude: latitude,
      longitude: longitude,
      timestamp: baseTime.add(Duration(seconds: offsetSec)),
    );
  }

  TrackingSession buildSession({
    String id = 'session-1',
    double distanceInMeters = 1200.0,
    List<LocationPoint>? pathPoints,
  }) {
    return TrackingSession(
      id: id,
      userId: 'user-1',
      activityType: ActivityType.jogging,
      startedAt: baseTime,
      status: SessionStatus.active,
      elapsedDuration: const Duration(minutes: 10),
      movingDuration: const Duration(minutes: 9),
      distanceInMeters: distanceInMeters,
      caloriesBurned: 95,
      averagePaceInSeconds: 300,
      pathPoints:
          pathPoints ??
          [
            buildPoint(37.5000, 127.0000, 0),
            buildPoint(37.5050, 127.0050, 120),
            buildPoint(37.5010, 127.0010, 240),
          ],
      missions: const [
        MissionInstance(
          id: 'mission-1',
          sessionId: 'session-1',
          missionTemplateId: 'tpl-distance',
          axis: MissionAxis.distance,
        ),
      ],
    );
  }

  setUpAll(() {
    registerFallbackValue(
      TrackingSession(
        id: 'fallback',
        userId: 'fallback-user',
        activityType: ActivityType.jogging,
        startedAt: DateTime.utc(2026, 1, 1),
      ),
    );
    registerFallbackValue(
      LocationPoint(
        latitude: 0,
        longitude: 0,
        timestamp: DateTime.utc(2026, 1, 1),
      ),
    );
    registerFallbackValue(
      const MissionInstance(
        id: 'fallback-mission',
        sessionId: 'fallback',
        missionTemplateId: 'tpl',
        axis: MissionAxis.distance,
      ),
    );
    registerFallbackValue(SessionStatus.active);
  });

  setUp(() {
    mockSessionService = MockSessionService();
    repository = SessionRepositoryLocal(sessionService: mockSessionService);
  });

  group('getActiveSession & getSession', () {
    test(
      'getActiveSession은 조회 성공 시 Ok를 반환하고 예외 시 DatabaseException을 반환한다',
      () async {
        final session = buildSession();
        when(
          () => mockSessionService.getActiveSession(),
        ).thenAnswer((_) async => session);

        final okResult = await repository.getActiveSession();
        switch (okResult) {
          case Ok<TrackingSession?>(:final value):
            expect(value, same(session));
          case Error<TrackingSession?>():
            fail('예상치 못한 Error 결과');
        }

        when(
          () => mockSessionService.getActiveSession(),
        ).thenThrow(Exception('sqlite error'));

        final errorResult = await repository.getActiveSession();
        switch (errorResult) {
          case Ok<TrackingSession?>():
            fail('예상치 못한 Ok 결과');
          case Error<TrackingSession?>(:final error):
            expect(error, isA<DatabaseException>());
        }
      },
    );

    test('getSession은 조회 성공 시 Ok를 반환하고 예외 시 SessionException을 반환한다', () async {
      final session = buildSession();
      when(
        () => mockSessionService.getSessionById('session-1'),
      ).thenAnswer((_) async => session);

      final okResult = await repository.getSession('session-1');
      switch (okResult) {
        case Ok<TrackingSession?>(:final value):
          expect(value, same(session));
        case Error<TrackingSession?>():
          fail('예상치 못한 Error 결과');
      }

      when(
        () => mockSessionService.getSessionById('session-1'),
      ).thenThrow(Exception('read error'));

      final errorResult = await repository.getSession('session-1');
      switch (errorResult) {
        case Ok<TrackingSession?>():
          fail('예상치 못한 Ok 결과');
        case Error<TrackingSession?>(:final error):
          expect(error, isA<SessionException>());
      }
    });
  });

  group('startSession & recordPoint & updateMission', () {
    test('startSession은 활성 상태의 TrackingSession을 생성해 저장하고 Ok로 반환한다', () async {
      when(
        () => mockSessionService.startSession(session: any(named: 'session')),
      ).thenAnswer((_) async {});

      final result = await repository.startSession(
        userId: 'user-1',
        activityType: ActivityType.riding,
        missions: const [],
      );

      switch (result) {
        case Ok<TrackingSession>(:final value):
          expect(value.userId, 'user-1');
          expect(value.activityType, ActivityType.riding);
          expect(value.status, SessionStatus.active);
        case Error<TrackingSession>():
          fail('예상치 못한 Error 결과');
      }
      verify(
        () => mockSessionService.startSession(session: any(named: 'session')),
      ).called(1);
    });

    test('recordPoint는 좌표 저장과 진행 지표 갱신을 순서대로 호출한다', () async {
      final point = buildPoint(37.5, 127.0, 10);
      when(
        () => mockSessionService.insertPoint(
          sessionId: 'session-1',
          point: point,
        ),
      ).thenAnswer((_) async {});
      when(
        () => mockSessionService.updateSessionProgress(
          sessionId: 'session-1',
          elapsedSeconds: 60,
          movingSeconds: 55,
          distance: 250.0,
          calories: 20,
          pace: 240,
          speed: null,
        ),
      ).thenAnswer((_) async {});

      final result = await repository.recordPoint(
        sessionId: 'session-1',
        point: point,
        elapsedDuration: const Duration(seconds: 60),
        movingDuration: const Duration(seconds: 55),
        totalDistanceInMeters: 250.0,
        caloriesBurned: 20,
        averagePaceInSeconds: 240,
      );

      expect(result, isA<Ok<void>>());
      verifyInOrder([
        () => mockSessionService.insertPoint(
          sessionId: 'session-1',
          point: point,
        ),
        () => mockSessionService.updateSessionProgress(
          sessionId: 'session-1',
          elapsedSeconds: 60,
          movingSeconds: 55,
          distance: 250.0,
          calories: 20,
          pace: 240,
          speed: null,
        ),
      ]);
    });

    test('updateMission은 실패 시 SessionException을 반환한다', () async {
      const mission = MissionInstance(
        id: 'mission-1',
        sessionId: 'session-1',
        missionTemplateId: 'tpl-1',
        axis: MissionAxis.distance,
        currentValue: 500,
      );
      when(
        () => mockSessionService.updateMission(mission),
      ).thenThrow(Exception('update failed'));

      final result = await repository.updateMission(mission);

      switch (result) {
        case Ok<void>():
          fail('예상치 못한 Ok 결과');
        case Error<void>(:final error):
          expect(error, isA<SessionException>());
      }
    });
  });

  group('pauseSession & resumeSession & discardSession', () {
    test(
      'pauseSession은 isAuto 여부에 따라 pausedManual 또는 pausedAuto 상태로 갱신한다',
      () async {
        when(
          () => mockSessionService.updateSessionStatus(
            sessionId: any(named: 'sessionId'),
            status: any(named: 'status'),
          ),
        ).thenAnswer((_) async {});

        final manualResult = await repository.pauseSession('session-1');
        final autoResult = await repository.pauseSession(
          'session-1',
          isAuto: true,
        );

        expect(manualResult, isA<Ok<void>>());
        expect(autoResult, isA<Ok<void>>());
        verify(
          () => mockSessionService.updateSessionStatus(
            sessionId: 'session-1',
            status: SessionStatus.pausedManual,
          ),
        ).called(1);
        verify(
          () => mockSessionService.updateSessionStatus(
            sessionId: 'session-1',
            status: SessionStatus.pausedAuto,
          ),
        ).called(1);
      },
    );

    test('resumeSession은 active 상태로 변경하고 discardSession은 세션을 삭제한다', () async {
      when(
        () => mockSessionService.updateSessionStatus(
          sessionId: 'session-1',
          status: SessionStatus.active,
        ),
      ).thenAnswer((_) async {});
      when(
        () => mockSessionService.deleteSession('session-1'),
      ).thenAnswer((_) async {});

      final resumeResult = await repository.resumeSession('session-1');
      final discardResult = await repository.discardSession('session-1');

      expect(resumeResult, isA<Ok<void>>());
      expect(discardResult, isA<Ok<void>>());
      verify(
        () => mockSessionService.updateSessionStatus(
          sessionId: 'session-1',
          status: SessionStatus.active,
        ),
      ).called(1);
      verify(() => mockSessionService.deleteSession('session-1')).called(1);
    });

    test('discardSession은 예외 발생 시 DatabaseException을 반환한다', () async {
      when(
        () => mockSessionService.deleteSession('session-1'),
      ).thenThrow(Exception('delete error'));

      final result = await repository.discardSession('session-1');

      switch (result) {
        case Ok<void>():
          fail('예상치 못한 Ok 결과');
        case Error<void>(:final error):
          expect(error, isA<DatabaseException>());
      }
    });
  });

  group('completeSession', () {
    const composition = SketchComposition(parts: {});

    test('대상 세션이 존재하지 않으면 NotFoundException을 반환한다', () async {
      when(
        () => mockSessionService.getSessionById('missing'),
      ).thenAnswer((_) async => null);

      final result = await repository.completeSession(
        sessionId: 'missing',
        sketchComposition: composition,
      );

      switch (result) {
        case Ok<SessionResult>():
          fail('예상치 못한 Ok 결과');
        case Error<SessionResult>(:final error):
          expect(error, isA<NotFoundException>());
      }
    });

    test(
      '유효 기준(거리 10m 이상, 좌표 3개 이상)에 미달하면 ValidationException을 반환한다',
      () async {
        final invalidSession = buildSession(
          distanceInMeters: 5.0,
          pathPoints: [
            buildPoint(37.5000, 127.0000, 0),
            buildPoint(37.5001, 127.0001, 10),
          ],
        );
        when(
          () => mockSessionService.getSessionById('session-1'),
        ).thenAnswer((_) async => invalidSession);

        final result = await repository.completeSession(
          sessionId: 'session-1',
          sketchComposition: composition,
        );

        switch (result) {
          case Ok<SessionResult>():
            fail('예상치 못한 Ok 결과');
          case Error<SessionResult>(:final error):
            expect(error, isA<ValidationException>());
        }
        verifyNever(
          () => mockSessionService.updateSessionStatus(
            sessionId: any(named: 'sessionId'),
            status: any(named: 'status'),
          ),
        );
      },
    );

    test(
      '유효한 세션을 완료하면 출발/도착지 기준 가장 먼 중간 좌표를 경유지로 선정하고 completed 상태로 갱신한다',
      () async {
        final start = buildPoint(37.5000, 127.0000, 0);
        final nearMid = buildPoint(37.5005, 127.0005, 60);
        final furthestMid = buildPoint(37.5200, 127.0200, 120);
        final end = buildPoint(37.5002, 127.0002, 180);

        final validSession = buildSession(
          distanceInMeters: 3000.0,
          pathPoints: [start, nearMid, furthestMid, end],
        );

        when(
          () => mockSessionService.getSessionById('session-1'),
        ).thenAnswer((_) async => validSession);
        when(
          () => mockSessionService.updateSessionStatus(
            sessionId: 'session-1',
            status: SessionStatus.completed,
          ),
        ).thenAnswer((_) async {});

        final result = await repository.completeSession(
          sessionId: 'session-1',
          sketchComposition: composition,
          routePolyline: 'encoded-polyline',
          resultSketchImageUrl: 'https://example.com/sketch.png',
        );

        switch (result) {
          case Ok<SessionResult>(:final value):
            expect(value.id, 'session-1');
            expect(value.startLocation, start);
            expect(value.waypoint, furthestMid);
            expect(value.endLocation, end);
            expect(value.routePolyline, 'encoded-polyline');
            expect(
              value.resultSketchImageUrl,
              'https://example.com/sketch.png',
            );
            expect(value.isShared, isFalse);
          case Error<SessionResult>():
            fail('예상치 못한 Error 결과');
        }

        verify(
          () => mockSessionService.updateSessionStatus(
            sessionId: 'session-1',
            status: SessionStatus.completed,
          ),
        ).called(1);
      },
    );
  });
}
