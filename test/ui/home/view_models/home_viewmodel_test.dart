import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:move_sketch/config/dependencies.dart';
import 'package:move_sketch/data/repositories/auth/auth_repository.dart';
import 'package:move_sketch/data/repositories/geocoding/geocoding_repository.dart';
import 'package:move_sketch/data/repositories/location/location_repository.dart';
import 'package:move_sketch/data/repositories/notification/push_notification_repository.dart';
import 'package:move_sketch/data/repositories/session/session_repository.dart';
import 'package:move_sketch/data/repositories/session_result/session_result_repository.dart';
import 'package:move_sketch/data/repositories/user/user_repository.dart';
import 'package:move_sketch/data/repositories/weather/weather_repository.dart';
import 'package:move_sketch/domain/models/enums/activity_type.dart';
import 'package:move_sketch/domain/models/enums/session_status.dart';
import 'package:move_sketch/domain/models/fixed/sketch_composition.dart';
import 'package:move_sketch/domain/models/session/location_point.dart';
import 'package:move_sketch/domain/models/session/session_result.dart';
import 'package:move_sketch/domain/models/session/tracking_session.dart';
import 'package:move_sketch/domain/models/social/user.dart';
import 'package:move_sketch/domain/models/weather/weather_info.dart';
import 'package:move_sketch/ui/home/view_models/home_viewmodel.dart';
import 'package:move_sketch/utils/exceptions.dart';
import 'package:move_sketch/utils/result.dart';

import '../../../helpers/firebase_test_helper.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockUserRepository extends Mock implements UserRepository {}

class MockPushNotificationRepository extends Mock
    implements PushNotificationRepository {}

class MockSessionRepository extends Mock implements SessionRepository {}

class MockSessionResultRepository extends Mock
    implements SessionResultRepository {}

class MockLocationRepository extends Mock implements LocationRepository {}

class MockWeatherRepository extends Mock implements WeatherRepository {}

class MockGeocodingRepository extends Mock implements GeocodingRepository {}

void main() {
  late MockAuthRepository mockAuthRepository;
  late MockUserRepository mockUserRepository;
  late MockPushNotificationRepository mockPushNotificationRepository;
  late MockSessionRepository mockSessionRepository;
  late MockSessionResultRepository mockSessionResultRepository;
  late MockLocationRepository mockLocationRepository;
  late MockWeatherRepository mockWeatherRepository;
  late MockGeocodingRepository mockGeocodingRepository;
  late ProviderContainer container;

  final baseTime = DateTime.utc(2026, 4, 1, 9, 0, 0);
  final testUser = User(
    uid: 'user-1',
    username: 'runner01',
    email: 'runner01@example.com',
    nickname: '러너',
    createdAt: baseTime,
  );
  final point = LocationPoint(
    latitude: 37.5,
    longitude: 127.0,
    timestamp: baseTime,
  );
  final testSession = TrackingSession(
    id: 'active-1',
    userId: 'user-1',
    activityType: ActivityType.jogging,
    startedAt: baseTime,
    status: SessionStatus.pausedManual,
  );
  final testLatestResult = SessionResult(
    id: 'result-1',
    userId: 'user-1',
    activityType: ActivityType.jogging,
    startedAt: baseTime,
    endedAt: baseTime.add(const Duration(minutes: 20)),
    elapsedDuration: const Duration(minutes: 20),
    distanceInMeters: 3200.0,
    caloriesBurned: 210,
    startLocation: point,
    waypoint: point,
    endLocation: point,
    sketchComposition: const SketchComposition(parts: {}),
    missions: const [],
    createdAt: baseTime.add(const Duration(minutes: 20)),
    isShared: false,
  );
  final testWeather = WeatherInfo(
    condition: '맑음',
    temperature: 18.5,
    iconCode: '01d',
    cityName: 'Seoul',
    observedAt: baseTime,
  );

  ProviderContainer createContainer() {
    return ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        authRepositoryProvider.overrideWithValue(mockAuthRepository),
        userRepositoryProvider.overrideWithValue(mockUserRepository),
        pushNotificationRepositoryProvider.overrideWithValue(
          mockPushNotificationRepository,
        ),
        sessionRepositoryProvider.overrideWithValue(mockSessionRepository),
        sessionResultRepositoryProvider.overrideWithValue(
          mockSessionResultRepository,
        ),
        locationRepositoryProvider.overrideWithValue(mockLocationRepository),
        weatherRepositoryProvider.overrideWithValue(mockWeatherRepository),
        geocodingRepositoryProvider.overrideWithValue(mockGeocodingRepository),
      ],
    );
  }

  setUpAll(() async {
    await setupFirebaseTestMocks();
  });

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    mockUserRepository = MockUserRepository();
    mockPushNotificationRepository = MockPushNotificationRepository();
    mockSessionRepository = MockSessionRepository();
    mockSessionResultRepository = MockSessionResultRepository();
    mockLocationRepository = MockLocationRepository();
    mockWeatherRepository = MockWeatherRepository();
    mockGeocodingRepository = MockGeocodingRepository();

    when(
      () => mockAuthRepository.authStateChanges,
    ).thenAnswer((_) => const Stream.empty());
    when(() => mockAuthRepository.currentUid).thenReturn('user-1');
    when(
      () => mockUserRepository.getCurrentUserProfile(),
    ).thenAnswer((_) async => Result.ok(testUser));
    when(
      () => mockPushNotificationRepository.initializePushNotifications(any()),
    ).thenAnswer((_) async => const Result.ok(null));
    when(
      () => mockPushNotificationRepository.onMessage,
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => mockPushNotificationRepository.onMessageOpenedApp,
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => mockPushNotificationRepository.getInitialMessage(),
    ).thenAnswer((_) async => null);

    when(
      () => mockSessionRepository.getActiveSession(),
    ).thenAnswer((_) async => Result.ok(testSession));
    when(
      () => mockSessionResultRepository.getLatestResult('user-1'),
    ).thenAnswer((_) async => Result.ok(testLatestResult));
    when(
      () => mockSessionResultRepository.getWeeklyCompletionStatus('user-1'),
    ).thenAnswer(
      (_) async =>
          const Result.ok([true, false, true, false, false, true, true]),
    );
    when(
      () => mockLocationRepository.getCurrentLocation(),
    ).thenAnswer((_) async => Result.ok(point));
    when(
      () => mockWeatherRepository.getCurrentWeather(
        latitude: any(named: 'latitude'),
        longitude: any(named: 'longitude'),
      ),
    ).thenAnswer((_) async => Result.ok(testWeather));
    when(
      () => mockGeocodingRepository.reverseGeocode(
        latitude: any(named: 'latitude'),
        longitude: any(named: 'longitude'),
      ),
    ).thenAnswer((_) async => '강남구 역삼동');

    container = createContainer();
  });

  tearDown(() {
    container.dispose();
  });

  group('build & 원격 데이터 후속 로딩', () {
    test('로그인된 사용자가 없으면 AuthException으로 AsyncError 상태가 된다', () async {
      when(() => mockAuthRepository.currentUid).thenReturn(null);

      final sub = container.listen(homeViewModelProvider, (_, _) {});
      await pumpEventQueue();

      final state = sub.read();
      expect(state, isA<AsyncError<HomeState>>());
      expect(state.error, isA<AuthException>());
      sub.close();
    });

    test('로컬 미완료 세션을 즉시 반환한 뒤 최근 결과, 주간 지표, 한글 지명 날씨를 후속 반영한다', () async {
      final sub = container.listen(homeViewModelProvider, (_, _) {});
      final initial = await container.read(homeViewModelProvider.future);
      expect(initial.uncompletedSession, testSession);

      await pumpEventQueue();
      final loaded = sub.read().value!;

      expect(loaded.latestResult, testLatestResult);
      expect(loaded.weeklyIndicator, [
        true,
        false,
        true,
        false,
        false,
        true,
        true,
      ]);
      expect(loaded.isLoadingWeather, isFalse);
      expect(loaded.weatherInfo?.cityName, '강남구 역삼동');
      sub.close();
    });

    test('위치 조회 실패 시 서울 기본 좌표로 날씨를 조회하고 역지오코딩 실패 시 기존 도시명을 유지한다', () async {
      when(
        () => mockLocationRepository.getCurrentLocation(),
      ).thenAnswer((_) async => const Result.error(LocationException('권한 없음')));
      when(
        () => mockGeocodingRepository.reverseGeocode(
          latitude: 37.5665,
          longitude: 126.9780,
        ),
      ).thenAnswer((_) async => '알 수 없는 위치');

      final sub = container.listen(homeViewModelProvider, (_, _) {});
      await container.read(homeViewModelProvider.future);
      await pumpEventQueue();

      final loaded = sub.read().value!;
      expect(loaded.weatherInfo?.cityName, 'Seoul');
      expect(loaded.isLoadingWeather, isFalse);
      verify(
        () => mockWeatherRepository.getCurrentWeather(
          latitude: 37.5665,
          longitude: 126.9780,
        ),
      ).called(1);
      sub.close();
    });
  });

  group('미완료 세션 상태 제어', () {
    test(
      'discardActiveSession 성공 시 uncompletedSession을 null로 비우고 실패 시 유지한다',
      () async {
        final sub = container.listen(homeViewModelProvider, (_, _) {});
        await container.read(homeViewModelProvider.future);
        await pumpEventQueue();
        final notifier = container.read(homeViewModelProvider.notifier);

        when(() => mockSessionRepository.discardSession('active-1')).thenAnswer(
          (_) async => const Result.error(DatabaseException('삭제 실패')),
        );
        await notifier.discardActiveSession('active-1');
        expect(sub.read().value?.uncompletedSession, testSession);

        when(
          () => mockSessionRepository.discardSession('active-1'),
        ).thenAnswer((_) async => const Result.ok(null));
        await notifier.discardActiveSession('active-1');
        expect(sub.read().value?.uncompletedSession, isNull);
        sub.close();
      },
    );

    test('clearUncompletedSession은 미완료 세션 참조를 즉시 비운다', () async {
      final sub = container.listen(homeViewModelProvider, (_, _) {});
      await container.read(homeViewModelProvider.future);
      await pumpEventQueue();

      container.read(homeViewModelProvider.notifier).clearUncompletedSession();
      expect(sub.read().value?.uncompletedSession, isNull);
      sub.close();
    });
  });
}
