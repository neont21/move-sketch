import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart' hide ActivityType;

import '../../../config/dependencies.dart';
import '../../../domain/models/enums/activity_type.dart';
import '../../../domain/models/enums/mission_axis.dart';
import '../../../domain/models/enums/session_status.dart';
import '../../../domain/models/fixed/mission_template.dart';
import '../../../domain/models/session/interval_tracking_state.dart';
import '../../../domain/models/session/location_point.dart';
import '../../../domain/models/session/mission_instance.dart';
import '../../../domain/models/session/route_exploration_tracking_state.dart';
import '../../../domain/models/session/sprint_tracking_state.dart';
import '../../../domain/models/session/tracking_session.dart';
import '../../../utils/exceptions.dart';
import '../../../utils/result.dart';

/// 실시간 운동 세션 추적 중 화면에 표시할 세션, 시간, 거리, 속도·페이스, 고도, 좌표 및 미션 상태를 보관하는 불변 상태 모델입니다.
@immutable
final class SessionTrackingState {
  /// 현재 추적 중인 운동 세션 메타데이터 및 상태.
  final TrackingSession session;

  /// 일시정지를 포함한 전체 경과 시간.
  final Duration elapsedDuration;

  /// 실제 이동이 감지된 순수 활동 시간.
  final Duration movingDuration;

  /// 현재까지 누적된 총 이동 거리. (미터 단위)
  final double distanceInMeters;

  /// 새로 개척한 고유 도로 누적 거리. (미터 단위)
  final double exploredDistanceInMeters;

  /// 현재까지 누적된 순 상승 고도. (미터 단위)
  final double elevationGainMeters;

  /// 현재까지 소모된 추정 칼로리. (kcal)
  final int caloriesBurned;

  /// 지수 이동 평균(EMA) 기반 현재 순간 페이스. (초/km 단위, 조깅 전용)
  final int? currentPaceInSeconds;

  /// 세션 전체 평균 페이스. (초/km 단위, 조깅 전용)
  final int? averagePaceInSeconds;

  /// 지수 이동 평균(EMA) 기반 현재 순간 속도. (km/h 단위, 라이딩 전용)
  final double? currentSpeedKmh;

  /// 세션 전체 평균 이동 속도. (km/h 단위, 라이딩 전용)
  final double? averageSpeedKmh;

  /// 세션 시작 이후 기록된 GPS 좌표 시퀀스.
  final List<LocationPoint> pathPoints;

  /// 실시간으로 진척도를 평가 중인 미션 인스턴스 목록.
  final List<MissionInstance> missions;

  /// GPS 첫 수신 전 지도 초기 카메라 포커싱에 사용하는 마지막 알려진 위치 좌표.
  final LocationPoint? initialLocation;

  const SessionTrackingState({
    required this.session,
    this.elapsedDuration = Duration.zero,
    this.movingDuration = Duration.zero,
    this.distanceInMeters = 0.0,
    this.exploredDistanceInMeters = 0.0,
    this.elevationGainMeters = 0.0,
    this.caloriesBurned = 0,
    this.currentPaceInSeconds,
    this.averagePaceInSeconds,
    this.currentSpeedKmh,
    this.averageSpeedKmh,
    this.pathPoints = const [],
    this.missions = const [],
    this.initialLocation,
  });

  /// 킬로미터 단위로 환산된 총 이동 거리.
  double get distanceInKm => distanceInMeters / 1000.0;

  /// 킬로미터 단위로 환산된 새 길 개척 거리.
  double get exploredDistanceInKm => exploredDistanceInMeters / 1000.0;

  /// 유효한 운동 기록으로 저장 가능한 최소 조건(10m 이상, 좌표 3개 이상) 충족 여부.
  bool get isValidSession => distanceInMeters >= 10.0 && pathPoints.length >= 3;

  /// 현재 세션의 진행 상태.
  SessionStatus get status => session.status;

  /// 세션이 일시정지 상태인지 여부.
  bool get isPaused => session.status.isPaused;

  /// 정지 감지로 인해 자동 일시정지된 상태인지 여부.
  bool get isPausedAuto => session.status.isPausedAuto;

  /// 사용자가 직접 일시정지 버튼을 눌러 멈춘 상태인지 여부.
  bool get isPausedManual => session.status.isPausedManual;

  /// GPS 좌표 목록([points])의 구간별 이동 거리와 속도를 계산해 순수 활동 시간을 복원합니다.
  static Duration calculateMovingDurationFromPoints(
    List<LocationPoint> points,
  ) {
    if (points.length < 2) {
      return Duration.zero;
    }

    int totalMovingMillis = 0;
    for (var index = 1; index < points.length; index++) {
      final previousPoint = points[index - 1];
      final currentPoint = points[index];

      final timeDiffMillis = currentPoint.timestamp
          .difference(previousPoint.timestamp)
          .inMilliseconds;
      if (timeDiffMillis <= 0 || timeDiffMillis > 60000) {
        continue;
      }

      final segmentDistance = Geolocator.distanceBetween(
        previousPoint.latitude,
        previousPoint.longitude,
        currentPoint.latitude,
        currentPoint.longitude,
      );

      final timeDiffSeconds = timeDiffMillis / 1000.0;
      final speedMps = segmentDistance / timeDiffSeconds;
      if (segmentDistance >= 1.0 && speedMps >= 0.2) {
        totalMovingMillis += timeDiffMillis;
      }
    }

    return Duration(milliseconds: totalMovingMillis);
  }

  /// GPS 좌표 목록([points])에서 급격한 노이즈(경사도 35% 초과)와 1m 미만 오차를 제외해 누적 상승 고도를 계산합니다.
  static double calculateElevationGainFromPoints(List<LocationPoint> points) {
    if (points.length < 2) {
      return 0.0;
    }

    double totalGain = 0.0;

    for (var index = 1; index < points.length; index++) {
      final previousPoint = points[index - 1];
      final currentPoint = points[index];

      if (previousPoint.altitude == null || currentPoint.altitude == null) {
        continue;
      }

      final deltaAltitude = currentPoint.altitude! - previousPoint.altitude!;

      if (deltaAltitude >= 1.0) {
        final segmentDistance = Geolocator.distanceBetween(
          previousPoint.latitude,
          previousPoint.longitude,
          currentPoint.latitude,
          currentPoint.longitude,
        );

        if (segmentDistance > 0 && (deltaAltitude / segmentDistance) <= 0.35) {
          totalGain += deltaAltitude;
        }
      }
    }

    return totalGain;
  }

  /// 로컬 DB에서 복구한 [TrackingSession]의 좌표 시퀀스를 바탕으로 [SessionTrackingState]를 복원합니다.
  factory SessionTrackingState.fromSession(
    TrackingSession session, {
    LocationPoint? initialLocation,
    double exploredDistanceInMeters = 0.0,
  }) {
    final restoredMovingDuration = calculateMovingDurationFromPoints(
      session.pathPoints,
    );
    final restoredElevationGain = calculateElevationGainFromPoints(
      session.pathPoints,
    );

    return SessionTrackingState(
      session: session,
      elapsedDuration: session.elapsedDuration,
      movingDuration: restoredMovingDuration,
      distanceInMeters: session.distanceInMeters,
      exploredDistanceInMeters: exploredDistanceInMeters,
      elevationGainMeters: restoredElevationGain,
      caloriesBurned: session.caloriesBurned,
      averagePaceInSeconds: session.averagePaceInSeconds,
      averageSpeedKmh: session.averageSpeedKmh,
      pathPoints: session.pathPoints,
      missions: session.missions,
      initialLocation: initialLocation,
    );
  }

  SessionTrackingState copyWith({
    TrackingSession? session,
    Duration? elapsedDuration,
    Duration? movingDuration,
    double? distanceInMeters,
    double? exploredDistanceInMeters,
    double? elevationGainMeters,
    int? caloriesBurned,
    ValueGetter<int?>? currentPaceInSeconds,
    ValueGetter<int?>? averagePaceInSeconds,
    ValueGetter<double?>? currentSpeedKmh,
    ValueGetter<double?>? averageSpeedKmh,
    List<LocationPoint>? pathPoints,
    List<MissionInstance>? missions,
    bool? isPaused,
    LocationPoint? initialLocation,
  }) {
    return SessionTrackingState(
      session: session ?? this.session,
      elapsedDuration: elapsedDuration ?? this.elapsedDuration,
      movingDuration: movingDuration ?? this.movingDuration,
      distanceInMeters: distanceInMeters ?? this.distanceInMeters,
      exploredDistanceInMeters:
          exploredDistanceInMeters ?? this.exploredDistanceInMeters,
      elevationGainMeters: elevationGainMeters ?? this.elevationGainMeters,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      currentPaceInSeconds: currentPaceInSeconds != null
          ? currentPaceInSeconds()
          : this.currentPaceInSeconds,
      averagePaceInSeconds: averagePaceInSeconds != null
          ? averagePaceInSeconds()
          : this.averagePaceInSeconds,
      currentSpeedKmh: currentSpeedKmh != null
          ? currentSpeedKmh()
          : this.currentSpeedKmh,
      averageSpeedKmh: averageSpeedKmh != null
          ? averageSpeedKmh()
          : this.averageSpeedKmh,
      pathPoints: pathPoints ?? this.pathPoints,
      missions: missions ?? this.missions,
      initialLocation: initialLocation ?? this.initialLocation,
    );
  }
}

/// 실시간 GPS 위치 스트림 구독, 1초 타이머 경과, 자동 일시정지/재개 및 미션 실시간 평가를 담당하는 ViewModel입니다.
final class SessionTrackingViewModel
    extends AsyncNotifier<SessionTrackingState> {
  static const Duration _autoPauseThreshold = Duration(seconds: 10);
  static const double _maxGpsAccuracyMeters = 50.0;
  static const double _minimumMovingSpeedMps = 0.2;
  static const double _stationarySensorSpeedThresholdMps = 0.2;
  static const int _locationDistanceFilterMeters = 1;

  Timer? _timer;
  StreamSubscription<LocationPoint>? _locationSubscription;
  DateTime? _lastTickTime;
  DateTime? _lastMovedAt;

  SessionStatus _currentTrackingStatus = SessionStatus.ready;

  IntervalTrackingState _intervalState = const IntervalTrackingState();
  SprintTrackingState _sprintState = const SprintTrackingState();
  RouteExplorationTrackingState _routeExplorationState =
      const RouteExplorationTrackingState();
  double? _smoothedSpeedMps;

  // 최근 window 시간 구간 내 유효 속도(3개 이상)의 평균을 구해 인터벌/스프린트 기준 속도로 사용합니다.
  double? _calculateRollingSpeedMps(
    List<LocationPoint> points, {
    Duration window = const Duration(seconds: 30),
  }) {
    if (points.isEmpty) {
      return null;
    }

    final latestTimestamp = points.last.timestamp;
    final validSpeeds = <double>[];

    for (int index = points.length - 1; index >= 0; index--) {
      final locationPoint = points[index];
      if (latestTimestamp.difference(locationPoint.timestamp) > window) {
        break;
      }
      if (locationPoint.speed != null &&
          locationPoint.speed! >= _minimumMovingSpeedMps) {
        validSpeeds.add(locationPoint.speed!);
      }
    }

    if (validSpeeds.length < 3) {
      return null;
    }

    final totalSpeedSum = validSpeeds.reduce(
      (accumulator, speedElement) => accumulator + speedElement,
    );
    return totalSpeedSum / validSpeeds.length;
  }

  // 직전 틱 이후 경과한 시간 차이를 계산하고 수동 일시정지 중에는 시간을 누적하지 않습니다.
  Duration _consumeElapsedDelta(SessionTrackingState current) {
    if (current.isPausedManual) {
      _lastTickTime = null;
      return Duration.zero;
    }

    final now = DateTime.now();
    if (_lastTickTime == null) {
      _lastTickTime = now;
      return Duration.zero;
    }

    final elapsedDelta = now.difference(_lastTickTime!);
    _lastTickTime = now;

    return elapsedDelta;
  }

  // 현재 주행 지표를 바탕으로 선택된 미션 인스턴스들의 달성도를 일괄 평가합니다.
  List<MissionInstance> _evaluateMissions({
    required List<MissionInstance> missions,
    required ActivityType activityType,
    required double distanceInKm,
    required double exploredDistanceInKm,
    required Duration movingDuration,
    required int? averagePaceInSeconds,
    required double? averageSpeedKmh,
  }) {
    final templates = MissionTemplate.getTemplatesFor(activityType);
    return missions.map((mission) {
      final template = templates
          .where((template) => template.id == mission.missionTemplateId)
          .firstOrNull;

      if (template == null ||
          (mission.axis == MissionAxis.pace && averagePaceInSeconds == null)) {
        return mission;
      }

      final double evalValue = switch (mission.axis) {
        MissionAxis.distance => distanceInKm,
        MissionAxis.duration => movingDuration.inMinutes.toDouble(),
        MissionAxis.pace => averagePaceInSeconds!.toDouble(),
        MissionAxis.speed => averageSpeedKmh ?? 0.0,
        MissionAxis.routeExploration => exploredDistanceInKm,
        MissionAxis.interval => _intervalState.count.toDouble(),
        MissionAxis.sprint => _sprintState.count.toDouble(),
        MissionAxis.unknown => 0.0,
      };

      return mission.evaluateWith(evalValue, template);
    }).toList();
  }

  // 1초 주기로 경과 시간, 자동 일시정지 감지, 칼로리 및 미션 진행도를 갱신하는 타이머를 시작합니다.
  void _startTimer() {
    _timer?.cancel();
    _lastTickTime = DateTime.now();
    _lastMovedAt = DateTime.now();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!ref.mounted) {
        return;
      }
      final current = state.value;

      if (current == null || current.isPausedManual) {
        return;
      }

      final elapsedDelta = _consumeElapsedDelta(current);
      final newElapsedDuration = current.elapsedDuration + elapsedDelta;

      final bool shouldAutoPause =
          current.session.isActive &&
          _lastMovedAt != null &&
          DateTime.now().difference(_lastMovedAt!) >= _autoPauseThreshold;

      final updatedStatus = shouldAutoPause
          ? SessionStatus.pausedAuto
          : current.status;

      if (shouldAutoPause) {
        FirebaseCrashlytics.instance.log(
          '운동 세션 자동 일시정지 감지 (sessionId=${current.session.id})',
        );
        ref
            .read(sessionRepositoryProvider)
            .pauseSession(current.session.id, isAuto: true);

        _updateForegroundNotification(SessionStatus.pausedAuto);
      }

      final newCalories = switch (current.session.activityType) {
        ActivityType.jogging =>
          ((current.distanceInKm * 60) + (current.elevationGainMeters * 0.10))
              .round(),
        ActivityType.riding =>
          ((current.distanceInKm * 30) + (current.elevationGainMeters * 0.05))
              .round(),
      };

      final updatedMissions = _evaluateMissions(
        missions: current.missions,
        activityType: current.session.activityType,
        distanceInKm: current.distanceInKm,
        exploredDistanceInKm: current.exploredDistanceInKm,
        movingDuration: current.movingDuration,
        averagePaceInSeconds: current.averagePaceInSeconds,
        averageSpeedKmh: current.averageSpeedKmh,
      );

      state = AsyncData(
        current.copyWith(
          elapsedDuration: newElapsedDuration,
          movingDuration: current.movingDuration,
          caloriesBurned: newCalories,
          missions: updatedMissions,
          session: current.session.copyWith(status: updatedStatus),
        ),
      );
    });
  }

  // 새 GPS 좌표 수신 시 정확도·속도 이상치를 필터링하고 거리·고도·페이스·미션을 갱신해 로컬 DB에 기록합니다.
  void _onNewLocationPoint(LocationPoint point) {
    final current = state.value;
    if (current == null || current.isPausedManual) {
      return;
    }

    if (point.accuracy != null && point.accuracy! > _maxGpsAccuracyMeters) {
      return;
    }

    final lastPoint = current.pathPoints.lastOrNull;
    double deltaDistance = 0.0;
    double deltaElevationGain = 0.0;
    Duration movingDurationDelta = Duration.zero;

    if (lastPoint != null) {
      deltaDistance = Geolocator.distanceBetween(
        lastPoint.latitude,
        lastPoint.longitude,
        point.latitude,
        point.longitude,
      );

      final timeDiffMillis = point.timestamp
          .difference(lastPoint.timestamp)
          .inMilliseconds;

      final timeDiffSeconds = timeDiffMillis / 1000.0;

      if (timeDiffSeconds < 0.5 || (deltaDistance / timeDiffSeconds) > 35.0) {
        return;
      }

      final speedMps = deltaDistance / timeDiffSeconds;

      final isStationaryBySensor =
          point.speed != null &&
          point.speed! < _stationarySensorSpeedThresholdMps;
      if (!isStationaryBySensor &&
          deltaDistance >= 1.0 &&
          speedMps >= _minimumMovingSpeedMps) {
        movingDurationDelta = Duration(milliseconds: timeDiffMillis);
        _lastMovedAt = DateTime.now();

        _routeExplorationState = _routeExplorationState.evaluate(
          latitude: point.latitude,
          longitude: point.longitude,
          deltaDistanceMeters: deltaDistance,
        );

        if (lastPoint.altitude != null && point.altitude != null) {
          final altitudeDifference = point.altitude! - lastPoint.altitude!;
          if (altitudeDifference >= 1.0 &&
              (altitudeDifference / deltaDistance) <= 0.35) {
            deltaElevationGain = altitudeDifference;
          }
        }
      } else {
        deltaDistance = 0.0;
      }
    }

    final bool shouldAutoResume =
        current.status.isPausedAuto && movingDurationDelta > Duration.zero;
    final updatedStatus = shouldAutoResume
        ? SessionStatus.active
        : current.status;

    if (shouldAutoResume) {
      FirebaseCrashlytics.instance.log(
        '운동 세션 자동 재개 감지 (sessionId=${current.session.id})',
      );
      ref.read(sessionRepositoryProvider).resumeSession(current.session.id);

      _updateForegroundNotification(SessionStatus.active);
    }

    final newDistance = current.distanceInMeters + deltaDistance;
    final newDistanceInKm = newDistance / 1000.0;
    final newElevationGain = current.elevationGainMeters + deltaElevationGain;

    final elapsedDelta = _consumeElapsedDelta(current);
    final newElapsedDuration = current.elapsedDuration + elapsedDelta;
    final newMovingDuration = current.movingDuration + movingDurationDelta;
    final activeSeconds = newMovingDuration.inMilliseconds / 1000.0;

    final newCalories = switch (current.session.activityType) {
      ActivityType.jogging =>
        ((newDistanceInKm * 60) + (newElevationGain * 0.10)).round(),
      ActivityType.riding =>
        ((newDistanceInKm * 30) + (newElevationGain * 0.05)).round(),
    };

    int? averagePaceInSeconds;
    int? currentPaceInSeconds;
    double? averageSpeedKmh;
    double? currentSpeedKmh;

    final updatedPoints = [...current.pathPoints, point];

    switch (current.session.activityType) {
      case ActivityType.jogging:
        if (newDistanceInKm > 0.03 && activeSeconds > 0) {
          averagePaceInSeconds = (activeSeconds / newDistanceInKm).round();
        }

        if (point.speed != null && point.speed! >= _minimumMovingSpeedMps) {
          _smoothedSpeedMps = (_smoothedSpeedMps == null)
              ? point.speed!
              : (_smoothedSpeedMps! * 0.7 + point.speed! * 0.3);

          currentPaceInSeconds = (1000.0 / _smoothedSpeedMps!).round();
        } else {
          _smoothedSpeedMps = null;
          currentPaceInSeconds = averagePaceInSeconds;
        }

        final rollingSpeedMps = _calculateRollingSpeedMps(
          updatedPoints,
          window: const Duration(seconds: 30),
        );

        final rollingBaselinePace =
            rollingSpeedMps != null && rollingSpeedMps >= _minimumMovingSpeedMps
            ? (1000.0 / rollingSpeedMps).round()
            : averagePaceInSeconds;

        _intervalState = _intervalState.evaluate(
          currentPaceInSeconds: currentPaceInSeconds,
          rollingBaselinePaceInSeconds: rollingBaselinePace,
          timestamp: point.timestamp,
        );
      case ActivityType.riding:
        if (activeSeconds > 0) {
          averageSpeedKmh = newDistanceInKm / (activeSeconds / 3600.0);
        }

        if (point.speed != null && point.speed! >= 0) {
          _smoothedSpeedMps = (_smoothedSpeedMps == null)
              ? point.speed!
              : (_smoothedSpeedMps! * 0.7 + point.speed! * 0.3);
          currentSpeedKmh = _smoothedSpeedMps! * 3.6;
        } else {
          _smoothedSpeedMps = null;
          currentSpeedKmh = averageSpeedKmh;
        }

        final rollingSpeedMps = _calculateRollingSpeedMps(
          updatedPoints,
          window: const Duration(seconds: 20),
        );

        final rollingBaselineSpeedKmh = rollingSpeedMps != null
            ? rollingSpeedMps * 3.6
            : averageSpeedKmh;

        _sprintState = _sprintState.evaluate(
          currentSpeedKmh: currentSpeedKmh,
          rollingBaselineSpeedKmh: rollingBaselineSpeedKmh,
          timestamp: point.timestamp,
        );
    }

    final updatedMissions = _evaluateMissions(
      missions: current.missions,
      activityType: current.session.activityType,
      distanceInKm: newDistanceInKm,
      exploredDistanceInKm: _routeExplorationState.exploredDistanceKm,
      movingDuration: newMovingDuration,
      averagePaceInSeconds: averagePaceInSeconds,
      averageSpeedKmh: averageSpeedKmh,
    );
    state = AsyncData(
      current.copyWith(
        elapsedDuration: newElapsedDuration,
        movingDuration: newMovingDuration,
        distanceInMeters: newDistance,
        exploredDistanceInMeters: _routeExplorationState.exploredDistanceMeters,
        elevationGainMeters: newElevationGain,
        caloriesBurned: newCalories,
        pathPoints: updatedPoints,
        currentPaceInSeconds: () => currentPaceInSeconds,
        averagePaceInSeconds: () => averagePaceInSeconds,
        currentSpeedKmh: () => currentSpeedKmh,
        averageSpeedKmh: () => averageSpeedKmh,
        missions: updatedMissions,
        session: current.session.copyWith(status: updatedStatus),
      ),
    );

    final sessionRepository = ref.read(sessionRepositoryProvider);
    sessionRepository.recordPoint(
      sessionId: current.session.id,
      point: point,
      elapsedDuration: newElapsedDuration,
      movingDuration: newMovingDuration,
      totalDistanceInMeters: newDistance,
      caloriesBurned: newCalories,
      averagePaceInSeconds: averagePaceInSeconds,
      averageSpeedKmh: averageSpeedKmh,
    );

    for (final mission in updatedMissions) {
      sessionRepository.updateMission(mission);
    }
  }

  // 활성 상태로 포그라운드 위치 스트림 구독을 시작합니다.
  void _startLocationTracking() {
    _subscribeLocationStream(SessionStatus.active);
  }

  // 추적 상태가 변경된 경우에만 포그라운드 알림 문구를 갱신하기 위해 위치 스트림을 재구독합니다.
  void _updateForegroundNotification(SessionStatus status) {
    if (_locationSubscription != null && _currentTrackingStatus == status) {
      return;
    }
    _subscribeLocationStream(status);
  }

  // 상태별 포그라운드 서비스 알림 문구를 구성해 GPS 위치 스트림을 구독합니다.
  void _subscribeLocationStream(SessionStatus status) {
    _currentTrackingStatus = status;
    _locationSubscription?.cancel();

    final (notificationTitle, notificationText) = switch (status) {
      SessionStatus.active => ('MoveSketch 세션 기록 중', '운동 경로를 실시간으로 측정하고 있습니다.'),
      SessionStatus.pausedAuto => (
        'MoveSketch 세션 자동 일시정지',
        '정지가 감지되어 멈춰 있습니다. 다시 이동하면 자동으로 재개됩니다.',
      ),
      SessionStatus.pausedManual => (
        'MoveSketch 세션 일시정지',
        '운동 세션이 일시정지되었습니다. 앱에서 언제든 재개할 수 있습니다.',
      ),
      _ => (null, null),
    };

    final locationRepository = ref.read(locationRepositoryProvider);

    _locationSubscription = locationRepository
        .getPositionStream(
          distanceFilterMeters: _locationDistanceFilterMeters,
          notificationTitle: notificationTitle,
          notificationText: notificationText,
        )
        .listen(
          _onNewLocationPoint,
          onError: (error, trace) {
            FirebaseCrashlytics.instance.recordError(
              error,
              trace,
              reason: '운동 세션 GPS 위치 스트림 오류',
              fatal: false,
            );
          },
        );
  }

  @override
  Future<SessionTrackingState> build() async {
    ref.onDispose(() {
      _timer?.cancel();
      _locationSubscription?.cancel();
    });

    final sessionRepository = ref.read(sessionRepositoryProvider);
    final result = await sessionRepository.getActiveSession();

    final TrackingSession? session;
    switch (result) {
      case Ok(:final value):
        session = value;
      case Error(:final error):
        throw error;
    }

    if (session == null) {
      throw const SessionException('세션이 시작되지 않았습니다.');
    }

    final TrackingSession currentSession;
    if (session.status.isPaused) {
      final resumeResult = await sessionRepository.resumeSession(session.id);
      switch (resumeResult) {
        case Ok():
          currentSession = session.copyWith(status: SessionStatus.active);
        case Error(:final error):
          throw error;
      }
    } else {
      currentSession = session;
    }

    final initialIntervalCount =
        currentSession.missions
            .where((mission) => mission.axis == MissionAxis.interval)
            .firstOrNull
            ?.currentValue
            .toInt() ??
        0;

    final initialSprintCount =
        currentSession.missions
            .where((mission) => mission.axis == MissionAxis.sprint)
            .firstOrNull
            ?.currentValue
            .toInt() ??
        0;

    _intervalState = IntervalTrackingState(count: initialIntervalCount);
    _sprintState = SprintTrackingState(count: initialSprintCount);

    final explorationRepository = ref.read(explorationRepositoryProvider);
    final visitedGeohashesResult = await explorationRepository
        .getVisitedGeohashes(currentSession.userId);

    final Set<String> pastVisitedGeohashes;

    switch (visitedGeohashesResult) {
      case Ok(:final value):
        pastVisitedGeohashes = value;
      case Error(:final error):
        FirebaseCrashlytics.instance.recordError(
          error,
          StackTrace.current,
          reason: '과거 방문 Geohash 이력 로드 실패 (빈 집합으로 폴백하여 세션 진행)',
          fatal: false,
        );
        pastVisitedGeohashes = const {};
    }

    _routeExplorationState = RouteExplorationTrackingState.fromSessionPoints(
      pastVisitedGeohashes: pastVisitedGeohashes,
      points: currentSession.pathPoints,
    );

    _startTimer();
    _startLocationTracking();

    FirebaseCrashlytics.instance.log(
      '운동 세션 트래킹 시작: sessionId=${currentSession.id}, activityType=${currentSession.activityType.name}',
    );
    final initialLocation = await ref
        .read(locationRepositoryProvider)
        .getLastKnownLocation();

    return SessionTrackingState.fromSession(
      currentSession,
      initialLocation: initialLocation,
      exploredDistanceInMeters: _routeExplorationState.exploredDistanceMeters,
    );
  }

  /// 사용자의 수동 요청으로 세션을 일시정지하고 타이머 및 포그라운드 알림을 갱신합니다.
  Future<void> pauseSessionManually() async {
    final current = state.value;
    if (current == null || current.isPausedManual) {
      return;
    }

    FirebaseCrashlytics.instance.log(
      '운동 세션 일시정지 (sessionId=${current.session.id})',
    );
    final sessionRepository = ref.read(sessionRepositoryProvider);
    final pauseResult = await sessionRepository.pauseSession(
      current.session.id,
      isAuto: false,
    );
    if (!ref.mounted) {
      return;
    }

    switch (pauseResult) {
      case Ok():
        break;
      case Error(:final error):
        FirebaseCrashlytics.instance.recordError(
          error,
          StackTrace.current,
          reason: '운동 세션 수동 일시정지 처리 실패',
          fatal: false,
        );
        return;
    }

    final elapsedDelta = _consumeElapsedDelta(current);
    final newElapsedDuration = current.elapsedDuration + elapsedDelta;
    _lastTickTime = null;

    state = AsyncData(
      current.copyWith(
        isPaused: true,
        elapsedDuration: newElapsedDuration,
        session: current.session.copyWith(status: SessionStatus.pausedManual),
      ),
    );

    _updateForegroundNotification(SessionStatus.pausedManual);
  }

  /// 일시정지된 운동 세션을 다시 활성 상태로 재개합니다.
  Future<void> resumeSession() async {
    final current = state.value;
    if (current == null || !current.isPaused) {
      return;
    }

    FirebaseCrashlytics.instance.log(
      '운동 세션 재개 (sessionId=${current.session.id})',
    );
    final sessionRepository = ref.read(sessionRepositoryProvider);
    final resumeResult = await sessionRepository.resumeSession(
      current.session.id,
    );
    if (!ref.mounted) {
      return;
    }

    switch (resumeResult) {
      case Ok():
        break;
      case Error(:final error):
        FirebaseCrashlytics.instance.recordError(
          error,
          StackTrace.current,
          reason: '운동 세션 재개 처리 실패',
          fatal: false,
        );
        return;
    }

    _lastTickTime = DateTime.now();
    _lastMovedAt = DateTime.now();

    state = AsyncData(
      current.copyWith(
        isPaused: false,
        session: current.session.copyWith(status: SessionStatus.active),
      ),
    );

    _updateForegroundNotification(SessionStatus.active);
  }

  /// 타이머와 위치 스트림 구독을 중단하고 현재 진행 중인 세션 데이터를 로컬 DB에서 폐기합니다.
  Future<void> discardSession() async {
    final current = state.value;
    if (current == null) {
      return;
    }

    _timer?.cancel();
    _locationSubscription?.cancel();

    FirebaseCrashlytics.instance.log(
      '운동 세션 폐기 (sessionId=${current.session.id})',
    );
    final sessionRepository = ref.read(sessionRepositoryProvider);
    await sessionRepository.discardSession(current.session.id);
  }
}

/// [SessionTrackingViewModel] 상태를 제공하는 자동 해제 [AsyncNotifierProvider].
final sessionTrackingViewModelProvider =
    AsyncNotifierProvider.autoDispose<
      SessionTrackingViewModel,
      SessionTrackingState
    >(() {
      return SessionTrackingViewModel();
    });
