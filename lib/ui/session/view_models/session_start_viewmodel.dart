import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/enums/activity_type.dart';
import '../../../domain/models/enums/mission_axis.dart';
import '../../../domain/models/fixed/mission_template.dart';
import '../../../domain/models/session/mission_instance.dart';
import '../../../domain/models/session/session_result.dart';
import '../../../domain/models/session/tracking_session.dart';
import '../../../utils/exceptions.dart';
import '../../../utils/result.dart';
import '../../auth/view_models/auth_viewmodel.dart';

/// 세션 시작 화면의 선택된 활동 유형, 미션 목록, 최근 기준값 및 시작 로딩 상태를 보관하는 불변 상태 모델입니다.
@immutable
final class SessionStartState {
  /// 현재 선택된 운동 활동 유형.
  final ActivityType activityType;

  /// 선택된 활동 유형에서 선택 가능한 미션 템플릿 목록.
  final List<MissionTemplate> missions;

  /// 최근 5회 운동 기록을 바탕으로 산출된 미션 축([MissionAxis])별 평균 기준값 맵.
  final Map<MissionAxis, double?> baselines;

  /// 사용자가 선택한 미션 템플릿 ID 목록. (최대 2개)
  final List<String> selectedMissionIds;

  /// 위치 권한 확인 및 세션 생성 진행 중 여부.
  final bool isLoading;

  const SessionStartState({
    this.activityType = ActivityType.jogging,
    this.missions = const [],
    this.baselines = const {},
    this.selectedMissionIds = const [],
    this.isLoading = false,
  });

  SessionStartState copyWith({
    ActivityType? activityType,
    List<MissionTemplate>? missions,
    Map<MissionAxis, double?>? baselines,
    List<String>? selectedMissionIds,
    bool? isLoading,
  }) {
    return SessionStartState(
      activityType: activityType ?? this.activityType,
      missions: missions ?? this.missions,
      baselines: baselines ?? this.baselines,
      selectedMissionIds: selectedMissionIds ?? this.selectedMissionIds,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  /// 미션 템플릿([template])의 최근 기준값이 있으면 평균 수치를, 없으면 기본 축 설명을 반환합니다.
  String getMissionDescription(MissionTemplate template) {
    final baseline = baselines[template.axis];
    if (baseline == null) {
      return template.axis.description;
    }
    switch (template.axis) {
      case MissionAxis.distance:
        return '최근 평균 ${baseline.toStringAsFixed(1)}km';
      case MissionAxis.pace:
        final totalSeconds = baseline.round();
        final minutes = totalSeconds ~/ 60;
        final seconds = totalSeconds % 60;
        return '최근 평균 $minutes분 ${seconds.toString().padLeft(2, '0')}초/km';
      case MissionAxis.speed:
        return '최근 평균 ${baseline.toStringAsFixed(1)}km/h';
      case MissionAxis.duration:
        return '최근 평균 ${baseline.round()}분';
      case MissionAxis.routeExploration:
        return '최근 평균 새 도로 ${baseline.toStringAsFixed(1)}km';
      case MissionAxis.interval:
        return '최근 평균 ${baseline.toStringAsFixed(1)}회 반복';
      case MissionAxis.sprint:
        return '최근 평균 ${baseline.toStringAsFixed(1)}회 반복';
      default:
        return template.axis.description;
    }
  }
}

/// 세션 시작 전 활동 종목 선택, 미션 최대 2개 선택, 최근 기준값 산출 및 세션 시작을 담당하는 ViewModel입니다.
final class SessionStartViewModel extends Notifier<SessionStartState> {
  // 최근 완료 세션 목록에서 각 미션 축별 평균 기준값을 계산합니다.
  Map<MissionAxis, double?> _calculateBaselines(
    ActivityType activityType,
    List<SessionResult> results,
  ) {
    if (results.isEmpty) {
      return const {};
    }

    final Map<MissionAxis, double?> baselines = {};

    final distances = results.map((result) => result.distanceInKm).toList();
    if (distances.isNotEmpty) {
      baselines[MissionAxis.distance] =
          distances.reduce((a, b) => a + b) / distances.length;
    }

    final durations = results
        .map((result) => result.movingDuration.inMinutes.toDouble())
        .toList();
    if (durations.isNotEmpty) {
      baselines[MissionAxis.duration] =
          durations.reduce((a, b) => a + b) / durations.length;
    }

    if (activityType == ActivityType.jogging) {
      final pacesInSeconds = results
          .map((result) => result.averagePaceInSeconds)
          .whereType<int>()
          .toList();
      if (pacesInSeconds.isNotEmpty) {
        baselines[MissionAxis.pace] =
            pacesInSeconds.reduce((a, b) => a + b) / pacesInSeconds.length;
      }
    }

    if (activityType == ActivityType.riding) {
      final speeds = results
          .map((result) => result.averageSpeedKmh)
          .whereType<double>()
          .toList();
      if (speeds.isNotEmpty) {
        baselines[MissionAxis.speed] =
            speeds.reduce((a, b) => a + b) / speeds.length;
      }
    }

    final routeValues = results
        .expand((result) => result.missions)
        .where((mission) => mission.axis == MissionAxis.routeExploration)
        .map((mission) => mission.currentValue)
        .toList();
    if (routeValues.isNotEmpty) {
      baselines[MissionAxis.routeExploration] =
          routeValues.reduce((a, b) => a + b) / routeValues.length;
    }

    final intervalValues = results
        .expand((result) => result.missions)
        .where((mission) => mission.axis == MissionAxis.interval)
        .map((mission) => mission.currentValue)
        .toList();
    if (intervalValues.isNotEmpty) {
      baselines[MissionAxis.interval] =
          intervalValues.reduce((a, b) => a + b) / intervalValues.length;
    }

    final sprintValues = results
        .expand((result) => result.missions)
        .where((mission) => mission.axis == MissionAxis.sprint)
        .map((mission) => mission.currentValue)
        .toList();
    if (sprintValues.isNotEmpty) {
      baselines[MissionAxis.sprint] =
          sprintValues.reduce((a, b) => a + b) / sprintValues.length;
    }
    return baselines;
  }

  // 선택된 활동 종목([type])의 최근 5회 기록을 조회해 미션 기준값을 비동기로 갱신합니다.
  Future<void> _loadBaselines(ActivityType type) async {
    final user = await ref.read(authViewModelProvider.future);
    if (!ref.mounted || user == null) {
      return;
    }

    final sessionResultRepository = ref.read(sessionResultRepositoryProvider);
    final results = await sessionResultRepository.getRecentResults(
      userId: user.uid,
      activityType: type,
      limit: 5,
    );

    if (!ref.mounted || state.activityType != type) {
      return;
    }

    switch (results) {
      case Ok(:final value):
        final baselines = _calculateBaselines(type, value);
        state = state.copyWith(baselines: baselines);
      case Error():
        break;
    }
  }

  @override
  SessionStartState build() {
    final initialMissions = MissionTemplate.getTemplatesFor(
      ActivityType.jogging,
    );
    _loadBaselines(ActivityType.jogging);

    return SessionStartState(
      activityType: ActivityType.jogging,
      missions: initialMissions,
      selectedMissionIds: const [],
    );
  }

  /// 활동 종목([type])을 변경하고 해당 종목의 미션 목록과 최근 기준값을 새로 불러옵니다.
  void setActivityType(ActivityType type) {
    if (state.activityType == type) {
      return;
    }
    state = state.copyWith(
      activityType: type,
      missions: MissionTemplate.getTemplatesFor(type),
      selectedMissionIds: const [],
    );
    _loadBaselines(type);
  }

  /// 미션([templateId]) 선택 상태를 토글합니다. (최대 2개까지 유지하며 초과 시 가장 먼저 선택한 항목 해제)
  void toggleMission(String templateId) {
    final selected = List<String>.from(state.selectedMissionIds);
    if (selected.contains(templateId)) {
      selected.remove(templateId);
    } else {
      if (selected.length >= 2) {
        selected.removeAt(0);
      }
      selected.add(templateId);
    }
    state = state.copyWith(selectedMissionIds: selected);
  }

  /// 위치 권한을 확인한 뒤 선택된 미션과 기준값을 포함해 신규 [TrackingSession]을 시작합니다.
  Future<Result<TrackingSession>> startSession() async {
    state = state.copyWith(isLoading: true);

    final locationRepository = ref.read(locationRepositoryProvider);
    final hasPermission = await locationRepository.checkAndRequestPermission();
    if (!ref.mounted) {
      return const Result.error(SessionException('세션 시작이 취소되었습니다.'));
    }

    if (!hasPermission) {
      state = state.copyWith(isLoading: false);

      return const Result.error(
        LocationException('운동 경로를 측정하려면 위치 권한과 GPS 활성화가 필요합니다.'),
      );
    }

    final currentUser = await ref.read(authViewModelProvider.future);
    if (!ref.mounted) {
      return const Result.error(SessionException('세션 시작이 취소되었습니다.'));
    }

    if (currentUser == null) {
      state = state.copyWith(isLoading: false);

      return const Result.error(AuthException('로그인된 사용자 정보를 찾을 수 없습니다.'));
    }

    final selectedMissions = state.missions
        .where((template) => state.selectedMissionIds.contains(template.id))
        .toList();

    final missions = selectedMissions
        .map(
          (template) => MissionInstance.fromTemplate(
            template: template,
            baselineValue: state.baselines[template.axis],
          ),
        )
        .toList();

    final sessionRepository = ref.read(sessionRepositoryProvider);
    final result = await sessionRepository.startSession(
      userId: currentUser.uid,
      activityType: state.activityType,
      missions: missions,
    );
    if (!ref.mounted) {
      return result;
    }

    state = state.copyWith(isLoading: false);
    return result;
  }
}

/// [SessionStartViewModel] 상태를 제공하는 자동 해제 [NotifierProvider].
final sessionStartViewModelProvider =
    NotifierProvider.autoDispose<SessionStartViewModel, SessionStartState>(() {
      return SessionStartViewModel();
    });
