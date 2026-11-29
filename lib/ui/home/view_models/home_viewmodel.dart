import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/session/session_result.dart';
import '../../../domain/models/session/tracking_session.dart';
import '../../../domain/models/weather/weather_info.dart';
import '../../../utils/exceptions.dart';
import '../../../utils/result.dart';
import '../../auth/view_models/auth_viewmodel.dart';

/// 홈 화면에 표시할 날씨, 최근 운동 결과, 주간 달성 현황 및 미완료 복구 세션을 보관하는 불변 상태 모델입니다.
@immutable
final class HomeState {
  /// 현재 위치 기반 기상 정보 및 한글 행정구역명.
  final WeatherInfo? weatherInfo;

  /// 가장 최근에 완료한 운동 세션 결과 요약.
  final SessionResult? latestResult;

  /// 오늘 포함 최근 7일간의 일별 운동 달성 여부 목록.
  final List<bool> weeklyIndicator;

  /// 비정상 종료 등으로 로컬 DB에 남아 있는 미완료 활성 세션.
  final TrackingSession? uncompletedSession;

  /// 날씨 정보 비동기 로딩 중 여부.
  final bool isLoadingWeather;

  const HomeState({
    this.weatherInfo,
    this.latestResult,
    this.weeklyIndicator = const [
      false,
      false,
      false,
      false,
      false,
      false,
      false,
    ],
    this.uncompletedSession,
    this.isLoadingWeather = true,
  });

  HomeState copyWith({
    ValueGetter<WeatherInfo?>? weatherInfo,
    ValueGetter<SessionResult?>? latestResult,
    List<bool>? weeklyIndicator,
    ValueGetter<TrackingSession?>? uncompletedSession,
    bool? isLoadingWeather,
  }) {
    return HomeState(
      weatherInfo: weatherInfo != null ? weatherInfo() : this.weatherInfo,
      latestResult: latestResult != null ? latestResult() : this.latestResult,
      weeklyIndicator: weeklyIndicator ?? this.weeklyIndicator,
      uncompletedSession: uncompletedSession != null
          ? uncompletedSession()
          : this.uncompletedSession,
      isLoadingWeather: isLoadingWeather ?? this.isLoadingWeather,
    );
  }
}

/// 홈 탭의 로컬 미완료 세션 확인과 원격 데이터 병렬 로딩을 조율하는 ViewModel입니다.
final class HomeViewModel extends AsyncNotifier<HomeState> {
  // 현재 좌표를 조회한 뒤 기상 정보와 한글 행정구역명을 병렬로 조회합니다.
  Future<WeatherInfo?> _fetchWeather() async {
    final locationRepository = ref.read(locationRepositoryProvider);
    final weatherRepository = ref.read(weatherRepositoryProvider);
    final geocodingRepository = ref.read(geocodingRepositoryProvider);

    double latitude;
    double longitude;

    final locationResult = await locationRepository.getCurrentLocation();
    switch (locationResult) {
      case Ok(:final value):
        latitude = value.latitude;
        longitude = value.longitude;
      case Error():
        latitude = 37.5665;
        longitude = 126.9780;
    }

    final (weatherResult, koreanAddress) = await (
      weatherRepository.getCurrentWeather(
        latitude: latitude,
        longitude: longitude,
      ),
      geocodingRepository.reverseGeocode(
        latitude: latitude,
        longitude: longitude,
      ),
    ).wait;

    switch (weatherResult) {
      case Ok(:final value):
        final finalCityName =
            (koreanAddress != '알 수 없는 위치' && koreanAddress.isNotEmpty)
            ? koreanAddress
            : value.cityName;
        return value.copyWith(cityName: finalCityName);
      case Error():
        return null;
    }
  }

  // 사용자의 가장 최근 완료 세션 결과를 원격 저장소에서 조회합니다.
  Future<SessionResult?> _fetchLatestResult(String userId) async {
    final sessionResultRepository = ref.read(sessionResultRepositoryProvider);
    final result = await sessionResultRepository.getLatestResult(userId);

    return switch (result) {
      Ok(:final value) => value,
      Error() => null,
    };
  }

  // 오늘 기준 최근 7일간의 운동 달성 여부 배열을 조회합니다.
  Future<List<bool>> _fetchWeeklyIndicator(String userId) async {
    final sessionResultRepository = ref.read(sessionResultRepositoryProvider);
    final result = await sessionResultRepository.getWeeklyCompletionStatus(
      userId,
    );

    return switch (result) {
      Ok(:final value) => value,
      Error() => const [false, false, false, false, false, false, false],
    };
  }

  // 로컬 SQLite에서 복구 가능한 미완료 활성 세션을 조회합니다.
  Future<TrackingSession?> _fetchUncompletedSession() async {
    final sessionRepository = ref.read(sessionRepositoryProvider);
    final result = await sessionRepository.getActiveSession();

    return switch (result) {
      Ok(:final value) => value,
      Error() => null,
    };
  }

  // 첫 화면 진입 지연을 막기 위해 원격 기록·주간 지표와 날씨 정보를 비동기로 후속 로드합니다.
  Future<void> _loadRemoteData(String userId) async {
    unawaited(() async {
      final (latestResult, weeklyIndicator) = await (
        _fetchLatestResult(userId),
        _fetchWeeklyIndicator(userId),
      ).wait;
      state = state.whenData(
        (current) => current.copyWith(
          latestResult: () => latestResult,
          weeklyIndicator: weeklyIndicator,
        ),
      );
    }());

    unawaited(() async {
      final weatherInfo = await _fetchWeather();
      state = state.whenData(
        (current) => current.copyWith(
          weatherInfo: () => weatherInfo,
          isLoadingWeather: false,
        ),
      );
    }());
  }

  @override
  Future<HomeState> build() async {
    final user = await ref.watch(authViewModelProvider.future);

    if (user == null) {
      throw const AuthException('로그인된 사용자 세션이 없습니다.');
    }

    final uncompletedSession = await _fetchUncompletedSession();

    _loadRemoteData(user.uid);

    return HomeState(uncompletedSession: uncompletedSession);
  }

  /// 로컬에 남아 있던 미완료 세션([sessionId])을 폐기하고 복구 안내 상태를 초기화합니다.
  Future<void> discardActiveSession(String sessionId) async {
    final sessionRepository = ref.read(sessionRepositoryProvider);
    final result = await sessionRepository.discardSession(sessionId);

    switch (result) {
      case Ok():
        state = state.whenData(
          (current) => current.copyWith(uncompletedSession: () => null),
        );
      case Error():
        break;
    }
  }

  /// 복구 모달을 닫거나 재개한 뒤 미완료 세션 상태 참조를 비웁니다.
  void clearUncompletedSession() {
    state = state.whenData(
      (current) => current.copyWith(uncompletedSession: () => null),
    );
  }
}

/// [HomeViewModel] 상태를 제공하는 전역 [AsyncNotifierProvider].
final homeViewModelProvider = AsyncNotifierProvider<HomeViewModel, HomeState>(
  () {
    return HomeViewModel();
  },
);
