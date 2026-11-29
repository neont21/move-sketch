import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/enums/activity_type.dart';
import '../../../domain/models/session/session_result.dart';
import '../../../utils/exceptions.dart';
import '../../../utils/result.dart';
import '../../auth/view_models/auth_viewmodel.dart';

/// 기록 탭의 월별 캘린더 기준 월, 해당 월의 세션 결과 목록 및 로딩 상태를 보관하는 불변 상태 모델입니다.
@immutable
final class HistoryState {
  /// 현재 캘린더가 표시 중인 연·월 기준일.
  final DateTime focusedMonth;

  /// [focusedMonth]에 해당하는 완료된 운동 세션 결과 목록.
  final List<SessionResult> results;

  /// 월 전환 시 목록 재조회 진행 중 여부.
  final bool isLoading;

  const HistoryState({
    required this.focusedMonth,
    this.results = const [],
    this.isLoading = false,
  });

  /// 해당 월에서 조깅 세션을 완료한 일 집합.
  Set<int> get dayJogging => results
      .where((result) => result.activityType == ActivityType.jogging)
      .map((result) => result.endedAt.day)
      .toSet();

  /// 해당 월에서 라이딩 세션을 완료한 일 집합.
  Set<int> get dayRiding => results
      .where((result) => result.activityType == ActivityType.riding)
      .map((result) => result.endedAt.day)
      .toSet();

  HistoryState copyWith({
    DateTime? focusedMonth,
    List<SessionResult>? results,
    bool? isLoading,
  }) {
    return HistoryState(
      focusedMonth: focusedMonth ?? this.focusedMonth,
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// 기록 탭의 월별 운동 기록 조회, 월 변경 및 기록 삭제를 담당하는 ViewModel입니다.
final class HistoryViewModel extends AsyncNotifier<HistoryState> {
  @override
  Future<HistoryState> build() async {
    final user = await ref.watch(authViewModelProvider.future);
    if (user == null) {
      throw const AuthException('로그인된 사용자 세션이 없습니다.');
    }

    final now = DateTime.now();
    final sessionResultRepository = ref.read(sessionResultRepositoryProvider);
    final result = await sessionResultRepository.getResultsByMonth(
      userId: user.uid,
      year: now.year,
      month: now.month,
    );

    switch (result) {
      case Ok(:final value):
        return HistoryState(
          focusedMonth: DateTime(now.year, now.month),
          results: value,
        );
      case Error(:final error):
        throw error;
    }
  }

  /// 캘린더 포커스 월을 [newMonth]로 변경하고 해당 월의 운동 기록을 조회합니다.
  Future<void> changeMonth(DateTime newMonth) async {
    final current = state.value;
    if (current == null) {
      return;
    }
    if (current.focusedMonth.year == newMonth.year &&
        current.focusedMonth.month == newMonth.month) {
      return;
    }

    state = AsyncData(
      current.copyWith(
        focusedMonth: DateTime(newMonth.year, newMonth.month),
        isLoading: true,
      ),
    );

    final user = await ref.read(authViewModelProvider.future);
    if (user == null) {
      state = AsyncData(current.copyWith(isLoading: false));
      return;
    }

    final sessionResultRepository = ref.read(sessionResultRepositoryProvider);
    final result = await sessionResultRepository.getResultsByMonth(
      userId: user.uid,
      year: newMonth.year,
      month: newMonth.month,
    );

    switch (result) {
      case Ok(:final value):
        state = AsyncData(
          current.copyWith(
            focusedMonth: DateTime(newMonth.year, newMonth.month),
            results: value,
            isLoading: false,
          ),
        );

      case Error():
        state = AsyncData(current.copyWith(isLoading: false));
    }
  }

  /// 지정된 운동 기록([sessionId])을 삭제하고 로컬 상태 목록에서 제거합니다. ([deletePostIfShared]가 `true`이면 공유 게시물도 함께 삭제)
  Future<Result<void>> deleteHistory(
    String sessionId, {
    required bool deletePostIfShared,
  }) async {
    final sessionResultRepository = ref.read(sessionResultRepositoryProvider);
    final result = await sessionResultRepository.deleteResult(
      sessionId,
      deletePostIfShared: deletePostIfShared,
    );

    switch (result) {
      case Ok():
        state = state.whenData((current) {
          return current.copyWith(
            results: current.results
                .where((result) => result.id != sessionId)
                .toList(),
          );
        });
      case Error():
        break;
    }

    return result;
  }
}

/// [HistoryViewModel] 상태를 제공하는 전역 [AsyncNotifierProvider].
final historyViewModelProvider =
    AsyncNotifierProvider<HistoryViewModel, HistoryState>(() {
      return HistoryViewModel();
    });
