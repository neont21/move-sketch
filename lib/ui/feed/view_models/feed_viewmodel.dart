import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/social/sketch_post.dart';
import '../../../utils/exceptions.dart';
import '../../../utils/result.dart';
import '../../auth/view_models/auth_viewmodel.dart';

/// 소셜 피드 탭의 게시물 목록, 새로고침·추가 페이징 진행 여부 및 마지막 페이지 도달 상태를 보관하는 불변 상태 모델입니다.
@immutable
final class FeedState {
  /// 피드에 표시 중인 스케치 게시물 목록.
  final List<SketchPost> sketches;

  /// 당겨서 새로고침 진행 중 여부.
  final bool isRefreshing;

  /// 하단 스크롤 추가 페이지 로딩 진행 중 여부.
  final bool isFetchingMore;

  /// 더 이상 불러올 이전 게시물이 없는지 여부.
  final bool hasReachedMax;

  const FeedState({
    this.sketches = const [],
    this.isRefreshing = false,
    this.isFetchingMore = false,
    this.hasReachedMax = false,
  });

  FeedState copyWith({
    List<SketchPost>? sketches,
    bool? isRefreshing,
    bool? isFetchingMore,
    bool? hasReachedMax,
  }) {
    return FeedState(
      sketches: sketches ?? this.sketches,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isFetchingMore: isFetchingMore ?? this.isFetchingMore,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }
}

/// 소셜 피드 탭의 커서 기반 무한 스크롤 조회, 새로고침 및 게시물 삭제를 담당하는 ViewModel입니다.
final class FeedViewModel extends AsyncNotifier<FeedState> {
  static const int _pageSize = 20;

  @override
  Future<FeedState> build() async {
    final user = await ref.watch(authViewModelProvider.future);
    if (user == null) {
      throw const AuthException('로그인된 사용자 세션이 없습니다.');
    }

    final sketchPostRepository = ref.read(sketchPostRepositoryProvider);
    final result = await sketchPostRepository.getFeedPosts(
      currentUserId: user.uid,
      limit: _pageSize,
    );

    switch (result) {
      case Ok(:final value):
        return FeedState(
          sketches: value,
          hasReachedMax: value.length < _pageSize,
        );
      case Error(:final error):
        throw error;
    }
  }

  /// 현재 마지막 게시물의 생성 시각을 커서로 삼아 다음 페이지 피드를 추가 조회합니다.
  Future<Result<void>> fetchMore() async {
    final current = state.value;

    if (current == null ||
        current.isFetchingMore ||
        current.hasReachedMax ||
        current.sketches.isEmpty) {
      return const Result.ok(null);
    }

    state = AsyncData(current.copyWith(isFetchingMore: true));
    final user = await ref.read(authViewModelProvider.future);
    if (user == null) {
      state = AsyncData(current.copyWith(isFetchingMore: false));
      return const Result.ok(null);
    }

    final sketchPostRepository = ref.read(sketchPostRepositoryProvider);
    final lastCreatedAt = current.sketches.last.createdAt;

    final result = await sketchPostRepository.getFeedPosts(
      currentUserId: user.uid,
      limit: _pageSize,
      lastCreatedAt: lastCreatedAt,
    );

    if (!ref.mounted) {
      return const Result.ok(null);
    }

    switch (result) {
      case Ok(:final value):
        state = AsyncData(
          current.copyWith(
            sketches: [...current.sketches, ...value],
            isFetchingMore: false,
            hasReachedMax: value.isEmpty || value.length < _pageSize,
          ),
        );
        return const Result.ok(null);
      case Error(:final error):
        state = AsyncData(current.copyWith(isFetchingMore: false));
        return Result.error(error);
    }
  }

  /// 첫 페이지 피드 게시물 목록을 서버에서 다시 불러와 상태를 초기화합니다.
  Future<Result<void>> refreshFeed() async {
    final current = state.value;
    if (current == null || current.isRefreshing) {
      return const Result.ok(null);
    }

    state = AsyncData(current.copyWith(isRefreshing: true));

    final user = await ref.read(authViewModelProvider.future);
    if (user == null) {
      state = AsyncData(current.copyWith(isRefreshing: false));
      return const Result.ok(null);
    }

    final sketchPostRepository = ref.read(sketchPostRepositoryProvider);
    final result = await sketchPostRepository.getFeedPosts(
      currentUserId: user.uid,
      limit: _pageSize,
    );

    if (!ref.mounted) {
      return const Result.ok(null);
    }

    switch (result) {
      case Ok(:final value):
        state = AsyncData(
          FeedState(sketches: value, hasReachedMax: value.length < _pageSize),
        );
        return const Result.ok(null);
      case Error(:final error):
        state = AsyncData(current.copyWith(isRefreshing: false));
        return Result.error(error);
    }
  }

  /// 지정된 게시물([sketchId])을 삭제하고 피드 목록 상태에서 즉시 제거합니다.
  Future<Result<void>> deletePost(String sketchId) async {
    final result = await ref
        .read(deleteSketchPostUseCaseProvider)
        .execute(sketchId);
    switch (result) {
      case Ok():
        final current = state.value;
        if (current != null) {
          state = AsyncData(
            current.copyWith(
              sketches: current.sketches
                  .where((sketch) => sketch.id != sketchId)
                  .toList(),
            ),
          );
        }
        return const Result.ok(null);
      case Error(:final error):
        return Result.error(error);
    }
  }
}

/// [FeedViewModel] 상태를 제공하는 전역 [AsyncNotifierProvider].
final feedViewModelProvider = AsyncNotifierProvider<FeedViewModel, FeedState>(
  () {
    return FeedViewModel();
  },
);
