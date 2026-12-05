import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:move_sketch/config/dependencies.dart';
import 'package:move_sketch/data/repositories/exploration/exploration_repository.dart';
import 'package:move_sketch/data/repositories/location/location_repository.dart';
import 'package:move_sketch/data/repositories/session/session_repository.dart';
import 'package:move_sketch/domain/models/enums/activity_type.dart';
import 'package:move_sketch/domain/models/enums/mission_axis.dart';
import 'package:move_sketch/domain/models/enums/session_status.dart';
import 'package:move_sketch/domain/models/session/location_point.dart';
import 'package:move_sketch/domain/models/session/mission_instance.dart';
import 'package:move_sketch/domain/models/session/tracking_session.dart';
import 'package:move_sketch/ui/session/view_models/session_tracking_viewmodel.dart';
import 'package:move_sketch/utils/exceptions.dart';
import 'package:move_sketch/utils/result.dart';

import '../../../helpers/firebase_test_helper.dart';

class MockSessionRepository extends Mock implements SessionRepository {}

class MockExplorationRepository extends Mock implements ExplorationRepository {}

class MockLocationRepository extends Mock implements LocationRepository {}

void main() {
  late MockSessionRepository mockSessionRepository;
  late MockExplorationRepository mockExplorationRepository;
  late MockLocationRepository mockLocationRepository;
  late StreamController<LocationPoint> positionController;
  late ProviderContainer container;

  final baseTime = DateTime.utc(2026, 4, 1, 9, 0, 0);

  LocationPoint buildPoint(
    double latitude,
    double longitude, {
    int offsetSec = 0,
    double? accuracy = 5.0,
    double? speed = 2.5,
    double? altitude = 10.0,
  }) {
    return LocationPoint(
      latitude: latitude,
      longitude: longitude,
      timestamp: baseTime.add(Duration(seconds: offsetSec)),
      accuracy: accuracy,
      speed: speed,
      altitude: altitude,
    );
  }

  TrackingSession buildSession({
    SessionStatus status = SessionStatus.active,
    List<LocationPoint> pathPoints = const [],
  }) {
    return TrackingSession(
      id: 'session-1',
      userId: 'user-1',
      activityType: ActivityType.jogging,
      startedAt: baseTime,
      status: status,
      pathPoints: pathPoints,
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

  ProviderContainer createContainer() {
    return ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        sessionRepositoryProvider.overrideWithValue(mockSessionRepository),
        explorationRepositoryProvider.overrideWithValue(
          mockExplorationRepository,
        ),
        locationRepositoryProvider.overrideWithValue(mockLocationRepository),
      ],
    );
  }

  setUpAll(() async {
    await setupFirebaseTestMocks();
    registerFallbackValue(
      LocationPoint(
        latitude: 0,
        longitude: 0,
        timestamp: DateTime.utc(2026, 1, 1),
      ),
    );
    registerFallbackValue(Duration.zero);
    registerFallbackValue(
      const MissionInstance(
        id: 'fallback',
        sessionId: 'fallback',
        missionTemplateId: 'tpl',
        axis: MissionAxis.distance,
      ),
    );
  });

  setUp(() {
    mockSessionRepository = MockSessionRepository();
    mockExplorationRepository = MockExplorationRepository();
    mockLocationRepository = MockLocationRepository();
    positionController = StreamController<LocationPoint>.broadcast();

    when(
      () => mockExplorationRepository.getVisitedGeohashes('user-1'),
    ).thenAnswer((_) async => const Result.ok(<String>{}));
    when(
      () => mockLocationRepository.getLastKnownLocation(),
    ).thenAnswer((_) async => buildPoint(37.5, 127.0));
    when(
      () => mockLocationRepository.getPositionStream(
        distanceFilterMeters: any(named: 'distanceFilterMeters'),
        notificationTitle: any(named: 'notificationTitle'),
        notificationText: any(named: 'notificationText'),
      ),
    ).thenAnswer((_) => positionController.stream);
    when(
      () => mockSessionRepository.recordPoint(
        sessionId: any(named: 'sessionId'),
        point: any(named: 'point'),
        elapsedDuration: any(named: 'elapsedDuration'),
        movingDuration: any(named: 'movingDuration'),
        totalDistanceInMeters: any(named: 'totalDistanceInMeters'),
        caloriesBurned: any(named: 'caloriesBurned'),
        averagePaceInSeconds: any(named: 'averagePaceInSeconds'),
        averageSpeedKmh: any(named: 'averageSpeedKmh'),
      ),
    ).thenAnswer((_) async => const Result.ok(null));
    when(
      () => mockSessionRepository.updateMission(any()),
    ).thenAnswer((_) async => const Result.ok(null));

    container = createContainer();
  });

  tearDown(() async {
    container.dispose();
    await positionController.close();
  });

  group('build (초기 상태 복원)', () {
    test('활성 세션이 없으면 SessionException으로 AsyncError 상태가 된다', () async {
      when(
        () => mockSessionRepository.getActiveSession(),
      ).thenAnswer((_) async => const Result.ok(null));

      final sub = container.listen(sessionTrackingViewModelProvider, (_, _) {});
      await pumpEventQueue();

      final state = sub.read();
      expect(state, isA<AsyncError<SessionTrackingState>>());
      expect(state.error, isA<SessionException>());
      sub.close();
    });

    test(
      '일시정지된 세션이 있으면 자동 재개 후 활성 상태로 초기화하고 Geohash 조회 실패 시 빈 집합으로 폴백한다',
      () async {
        final pausedSession = buildSession(status: SessionStatus.pausedManual);
        when(
          () => mockSessionRepository.getActiveSession(),
        ).thenAnswer((_) async => Result.ok(pausedSession));
        when(
          () => mockSessionRepository.resumeSession('session-1'),
        ).thenAnswer((_) async => const Result.ok(null));
        when(
          () => mockExplorationRepository.getVisitedGeohashes('user-1'),
        ).thenAnswer(
          (_) async => const Result.error(DatabaseException('조회 실패')),
        );

        final sub = container.listen(
          sessionTrackingViewModelProvider,
          (_, _) {},
        );
        final state = await container.read(
          sessionTrackingViewModelProvider.future,
        );

        expect(state.status, SessionStatus.active);
        expect(state.initialLocation, isNotNull);
        verify(
          () => mockSessionRepository.resumeSession('session-1'),
        ).called(1);
        sub.close();
      },
    );
  });

  group('수동 일시정지 및 재개', () {
    test(
      'pauseSessionManually 성공 시 pausedManual 상태로 전이하고 실패 시 상태를 유지한다',
      () async {
        when(
          () => mockSessionRepository.getActiveSession(),
        ).thenAnswer((_) async => Result.ok(buildSession()));

        final sub = container.listen(
          sessionTrackingViewModelProvider,
          (_, _) {},
        );
        await container.read(sessionTrackingViewModelProvider.future);
        final notifier = container.read(
          sessionTrackingViewModelProvider.notifier,
        );

        when(
          () => mockSessionRepository.pauseSession('session-1', isAuto: false),
        ).thenAnswer(
          (_) async => const Result.error(SessionException('일시정지 실패')),
        );
        await notifier.pauseSessionManually();
        expect(sub.read().value?.status, SessionStatus.active);

        when(
          () => mockSessionRepository.pauseSession('session-1', isAuto: false),
        ).thenAnswer((_) async => const Result.ok(null));
        await notifier.pauseSessionManually();

        final updated = sub.read().value!;
        expect(updated.status, SessionStatus.pausedManual);
        expect(updated.isPausedManual, isTrue);
        sub.close();
      },
    );

    test('resumeSession 성공 시 pausedManual에서 active 상태로 복귀한다', () async {
      when(
        () => mockSessionRepository.getActiveSession(),
      ).thenAnswer((_) async => Result.ok(buildSession()));
      when(
        () => mockSessionRepository.pauseSession('session-1', isAuto: false),
      ).thenAnswer((_) async => const Result.ok(null));
      when(
        () => mockSessionRepository.resumeSession('session-1'),
      ).thenAnswer((_) async => const Result.ok(null));

      final sub = container.listen(sessionTrackingViewModelProvider, (_, _) {});
      await container.read(sessionTrackingViewModelProvider.future);
      final notifier = container.read(
        sessionTrackingViewModelProvider.notifier,
      );

      await notifier.pauseSessionManually();
      expect(sub.read().value?.isPausedManual, isTrue);

      await notifier.resumeSession();
      final resumed = sub.read().value!;
      expect(resumed.status, SessionStatus.active);
      expect(resumed.isPaused, isFalse);
      sub.close();
    });
  });

  group('GPS 스트림 수신 및 세션 폐기', () {
    test('정확도 50m 초과 좌표는 무시하고 유효 좌표 수신 시 거리와 경로를 누적 기록한다', () async {
      when(
        () => mockSessionRepository.getActiveSession(),
      ).thenAnswer((_) async => Result.ok(buildSession()));

      final sub = container.listen(sessionTrackingViewModelProvider, (_, _) {});
      await container.read(sessionTrackingViewModelProvider.future);

      positionController.add(
        buildPoint(37.5000, 127.0000, accuracy: 80.0, offsetSec: 1),
      );
      await pumpEventQueue();
      expect(sub.read().value?.pathPoints, isEmpty);

      positionController.add(
        buildPoint(37.5000, 127.0000, accuracy: 5.0, offsetSec: 2),
      );
      positionController.add(
        buildPoint(37.5010, 127.0000, accuracy: 5.0, offsetSec: 12),
      );
      await pumpEventQueue();

      final updated = sub.read().value!;
      expect(updated.pathPoints, hasLength(2));
      expect(updated.distanceInMeters, greaterThan(50.0));
      verify(
        () => mockSessionRepository.recordPoint(
          sessionId: 'session-1',
          point: any(named: 'point'),
          elapsedDuration: any(named: 'elapsedDuration'),
          movingDuration: any(named: 'movingDuration'),
          totalDistanceInMeters: any(named: 'totalDistanceInMeters'),
          caloriesBurned: any(named: 'caloriesBurned'),
          averagePaceInSeconds: any(named: 'averagePaceInSeconds'),
          averageSpeedKmh: any(named: 'averageSpeedKmh'),
        ),
      ).called(2);
      sub.close();
    });

    test('discardSession은 로컬 세션 삭제를 호출한다', () async {
      when(
        () => mockSessionRepository.getActiveSession(),
      ).thenAnswer((_) async => Result.ok(buildSession()));
      when(
        () => mockSessionRepository.discardSession('session-1'),
      ).thenAnswer((_) async => const Result.ok(null));

      final sub = container.listen(sessionTrackingViewModelProvider, (_, _) {});
      await container.read(sessionTrackingViewModelProvider.future);
      await container
          .read(sessionTrackingViewModelProvider.notifier)
          .discardSession();

      verify(() => mockSessionRepository.discardSession('session-1')).called(1);
      sub.close();
    });
  });
}
