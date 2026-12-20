import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/social/comment.dart';
import '../../../domain/models/social/sketch_post.dart';
import '../../../utils/exceptions.dart';
import '../../../utils/result.dart';
import '../../auth/view_models/auth_viewmodel.dart';

/// 게시물 상세 화면의 스케치 게시물, 필터링·정렬된 댓글 목록, 차단 목록 및 인터랙션 상태를 보관하는 불변 상태 모델입니다.
@immutable
final class FeedPostState {
  /// 상세 화면에 표시 중인 스케치 게시물.
  final SketchPost sketch;

  /// 원댓글과 대댓글 계층 순으로 정렬된 댓글 목록.
  final List<Comment> comments;

  /// 댓글 마스킹 및 숨김 처리에 사용하는 양방향 차단 사용자 UID 집합.
  final Set<String> blockedUserIds;

  /// 응원 토글 요청 진행 중 여부.
  final bool isTogglingCheer;

  /// 댓글 또는 답글 등록 요청 진행 중 여부.
  final bool isSubmittingComment;

  const FeedPostState({
    required this.sketch,
    this.comments = const [],
    this.blockedUserIds = const {},
    this.isTogglingCheer = false,
    this.isSubmittingComment = false,
  });

  FeedPostState copyWith({
    SketchPost? sketch,
    List<Comment>? comments,
    Set<String>? blockedUserIds,
    bool? isTogglingCheer,
    bool? isSubmittingComment,
  }) {
    return FeedPostState(
      sketch: sketch ?? this.sketch,
      comments: comments ?? this.comments,
      blockedUserIds: blockedUserIds ?? this.blockedUserIds,
      isTogglingCheer: isTogglingCheer ?? this.isTogglingCheer,
      isSubmittingComment: isSubmittingComment ?? this.isSubmittingComment,
    );
  }
}

/// 특정 피드 게시물([sketchId])의 상세 조회, 응원 토글, 댓글·답글 작성 및 삭제를 담당하는 ViewModel입니다.
final class FeedPostViewModel extends AsyncNotifier<FeedPostState> {
  /// 조회 대상 스케치 게시물 식별자.
  final String sketchId;

  FeedPostViewModel(this.sketchId);

  // 차단·삭제된 댓글을 걸러내되 활성 답글이 달린 삭제 원댓글은 마스킹 표시를 위해 유지해 계층 순으로 정렬합니다.
  List<Comment> _organizeComments(
    List<Comment> rawComments,
    Set<String> blockedUserIds,
  ) {
    bool isActive(Comment comment) =>
        !comment.isDeleted && !blockedUserIds.contains(comment.authorId);
    final roots = rawComments.where((comment) => !comment.isReply).toList();
    final replies = rawComments.where((comment) => comment.isReply).toList();

    final activeReplies = replies.where(isActive).toList();
    final parentIdsWithActiveReplies = activeReplies
        .map((reply) => reply.parentCommentId!)
        .toSet();

    final visibleRoots = roots.where((root) {
      if (isActive(root)) {
        return true;
      }
      return parentIdsWithActiveReplies.contains(root.id);
    }).toList();

    final List<Comment> organized = [];
    for (final root in visibleRoots) {
      organized.add(root);
      organized.addAll(
        activeReplies.where((reply) => reply.parentCommentId == root.id),
      );
    }
    return organized;
  }

  @override
  Future<FeedPostState> build() async {
    final user = await ref.watch(authViewModelProvider.future);
    if (user == null) {
      throw const AuthException('로그인된 사용자 세션이 없습니다.');
    }

    final sketchPostRepository = ref.read(sketchPostRepositoryProvider);
    final friendshipRepository = ref.read(friendshipRepositoryProvider);

    final (postResult, commentResult, blockedIdsResult) = await (
      sketchPostRepository.getPostById(sketchId),
      sketchPostRepository.getComments(sketchId),
      friendshipRepository.getBlockedUserIds(user.uid),
    ).wait;

    final SketchPost sketch = switch (postResult) {
      Ok(:final value) =>
        value ?? (throw const NotFoundException('스케치를 찾을 수 없습니다.')),
      Error(:final error) => throw error,
    };

    final List<Comment> rawComments = switch (commentResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    final Set<String> blockedUserIds = switch (blockedIdsResult) {
      Ok(:final value) => value.toSet(),
      Error() => const <String>{},
    };

    final List<Comment> organizedComments = _organizeComments(
      rawComments,
      blockedUserIds,
    );

    return FeedPostState(
      sketch: sketch,
      comments: organizedComments,
      blockedUserIds: blockedUserIds,
    );
  }

  /// 게시물 응원 상태를 낙관적 UI 업데이트로 전환하고, 서버 반영 실패 시 이전 상태로 롤백합니다.
  Future<Result<void>> toggleCheer() async {
    final current = state.value;
    if (current == null || current.isTogglingCheer) {
      return const Result.ok(null);
    }

    final user = await ref.read(authViewModelProvider.future);
    if (user == null) {
      return const Result.ok(null);
    }

    final isCheered = current.sketch.isCheeredBy(user.uid);
    state = AsyncData(
      current.copyWith(
        sketch: current.sketch.toggleCheer(user.uid),
        isTogglingCheer: true,
      ),
    );

    final toggleCheerUseCase = ref.read(toggleCheerUseCaseProvider);
    final result = await toggleCheerUseCase.execute(
      sketchId: sketchId,
      sketchAuthorId: current.sketch.authorId,
      isCurrentlyCheered: isCheered,
    );
    if (!ref.mounted) {
      return result;
    }

    switch (result) {
      case Ok():
        state = AsyncData(state.value!.copyWith(isTogglingCheer: false));
        return const Result.ok(null);
      case Error(:final error):
        state = AsyncData(current.copyWith(isTogglingCheer: false));
        return Result.error(error);
    }
  }

  /// 본문([text])과 선택적 부모 댓글([parentCommentId])을 기반으로 댓글 또는 답글을 등록합니다.
  Future<Result<void>> addComment({
    required String text,
    String? parentCommentId,
  }) async {
    final current = state.value;
    if (current == null || current.isSubmittingComment) {
      return const Result.ok(null);
    }

    final parentComment = parentCommentId != null
        ? current.comments
              .where((comment) => comment.id == parentCommentId)
              .firstOrNull
        : null;

    state = AsyncData(current.copyWith(isSubmittingComment: true));

    final addCommentUseCase = ref.read(addCommentUseCaseProvider);
    final result = await addCommentUseCase.execute(
      sketchId: sketchId,
      sketchAuthorId: current.sketch.authorId,
      text: text,
      parentCommentId: parentCommentId,
      parentCommentAuthorId: parentComment?.authorId,
    );
    if (!ref.mounted) {
      return const Result.ok(null);
    }

    switch (result) {
      case Ok(:final value):
        state = AsyncData(
          current.copyWith(
            comments: [...current.comments, value],
            sketch: current.sketch.copyWith(
              commentCount: current.sketch.commentCount + 1,
            ),
            isSubmittingComment: false,
          ),
        );
        return const Result.ok(null);
      case Error(:final error):
        state = AsyncData(current.copyWith(isSubmittingComment: false));
        return Result.error(error);
    }
  }

  /// 지정된 댓글([commentId])을 논리 삭제하고 댓글 목록 및 댓글 수를 갱신합니다.
  Future<Result<void>> deleteComment(String commentId) async {
    final current = state.value;
    if (current == null) {
      return const Result.ok(null);
    }

    final sketchPostRepository = ref.read(sketchPostRepositoryProvider);
    final result = await sketchPostRepository.deleteComment(
      sketchId: sketchId,
      commentId: commentId,
    );
    if (!ref.mounted) {
      return result;
    }

    switch (result) {
      case Ok():
        final updatedRawComments = current.comments.map((comment) {
          if (comment.id == commentId) {
            return comment.copyWith(deletedAt: () => DateTime.now());
          }
          return comment;
        }).toList();
        final updatedComments = _organizeComments(
          updatedRawComments,
          current.blockedUserIds,
        );

        state = AsyncData(
          current.copyWith(
            comments: updatedComments,
            sketch: current.sketch.copyWith(
              commentCount: current.sketch.commentCount - 1,
            ),
          ),
        );
        return const Result.ok(null);
      case Error(:final error):
        return Result.error(error);
    }
  }

  /// 현재 상세 화면의 스케치 게시물을 삭제합니다.
  Future<Result<void>> deletePost() async {
    final deleteSketchPostUseCase = ref.read(deleteSketchPostUseCaseProvider);
    return deleteSketchPostUseCase.execute(sketchId);
  }
}

/// 게시물 ID([sketchId])별 [FeedPostViewModel] 상태를 제공하는 자동 해제 패밀리 [AsyncNotifierProvider].
final feedPostViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<FeedPostViewModel, FeedPostState, String>(
      (sketchId) => FeedPostViewModel(sketchId),
    );
