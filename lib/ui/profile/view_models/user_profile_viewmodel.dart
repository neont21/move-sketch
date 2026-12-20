import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/enums/friendship_status.dart';
import '../../../domain/models/social/friendship.dart';
import '../../../domain/models/social/sketch_post.dart';
import '../../../domain/models/social/user.dart';
import '../../../utils/exceptions.dart';
import '../../../utils/result.dart';
import '../../auth/view_models/auth_viewmodel.dart';

/// 다른 사용자 프로필 화면의 대상 사용자, 친구 관계, 함께 아는 친구, 공유 스케치 및 차단 상태를 보관하는 불변 상태 모델입니다.
@immutable
final class UserProfileState {
  /// 조회 대상 사용자 프로필 정보.
  final User user;

  /// 현재 로그인된 본인 UID.
  final String currentUserId;

  /// 두 사용자 간의 친구 관계 문서.
  final Friendship? friendship;

  /// 본인과 대상 사용자가 함께 아는 친구 목록.
  final List<UserSummary> mutualFriends;

  /// 대상 사용자가 공유한 스케치 게시물 목록.
  final List<SketchPost> sketches;

  /// 본인이 대상 사용자를 차단한 상태인지 여부.
  final bool isBlocked;

  /// 친구 요청·수락·차단 등 액션 진행 중 여부.
  final bool isProcessing;

  const UserProfileState({
    required this.user,
    required this.currentUserId,
    this.friendship,
    this.mutualFriends = const [],
    this.sketches = const [],
    this.isBlocked = false,
    this.isProcessing = false,
  });

  /// 대상 사용자와 수락된 친구 관계인지 여부.
  bool get isFriend => friendship?.status == FriendshipStatus.accepted;

  /// 본인이 대상 사용자를 관심 친구로 지정했는지 여부.
  bool get isFavorite => friendship?.isFavoriteOf(currentUserId) ?? false;

  /// 본인이 대상 사용자에게 친구 요청을 보낸 대기 상태인지 여부.
  bool get isSentRequest =>
      friendship?.status == FriendshipStatus.pending &&
      friendship?.requesterId == currentUserId;

  /// 대상 사용자로부터 친구 요청을 받은 대기 상태인지 여부.
  bool get isReceivedRequest =>
      friendship?.status == FriendshipStatus.pending &&
      friendship?.receiverId == currentUserId;

  UserProfileState copyWith({
    User? user,
    String? currentUserId,
    Friendship? Function()? friendship,
    List<UserSummary>? mutualFriends,
    List<SketchPost>? sketches,
    bool? isBlocked,
    bool? isProcessing,
  }) {
    return UserProfileState(
      user: user ?? this.user,
      currentUserId: currentUserId ?? this.currentUserId,
      friendship: friendship != null ? friendship() : this.friendship,
      mutualFriends: mutualFriends ?? this.mutualFriends,
      sketches: sketches ?? this.sketches,
      isBlocked: isBlocked ?? this.isBlocked,
      isProcessing: isProcessing ?? this.isProcessing,
    );
  }
}

/// 특정 아이디([targetUsername]) 사용자의 프로필, 관계 상태, 함께 아는 친구 및 관심 친구 토글을 담당하는 ViewModel입니다.
final class UserProfileViewModel extends AsyncNotifier<UserProfileState> {
  /// 조회 대상 사용자 아이디.
  final String targetUsername;

  UserProfileViewModel(this.targetUsername);

  @override
  Future<UserProfileState> build() async {
    final user = await ref.watch(authViewModelProvider.future);
    if (user == null) {
      throw const AuthException('로그인된 사용자 세션이 없습니다.');
    }

    final userRepository = ref.read(userRepositoryProvider);
    final friendshipRepository = ref.read(friendshipRepositoryProvider);
    final sketchPostRepository = ref.read(sketchPostRepositoryProvider);

    final profileResult = await userRepository.getUserByUsername(
      targetUsername,
    );
    final targetUser = switch (profileResult) {
      Ok(:final value) =>
        value ?? (throw const NotFoundException('사용자를 찾을 수 없습니다.')),
      Error(:final error) => throw error,
    };

    if (targetUser.isDeleted) {
      throw const NotFoundException('탈퇴한 사용자입니다.');
    }

    final (friendshipResult, mutualFriendsResult, blockedUsersResult) = await (
      friendshipRepository.getFriendship(
        currentUserId: user.uid,
        targetUserId: targetUser.uid,
      ),
      friendshipRepository.getMutualFriends(
        currentUserId: user.uid,
        targetUserId: targetUser.uid,
      ),
      friendshipRepository.getBlockedUsers(user.uid),
    ).wait;

    final friendship = switch (friendshipResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    final mutualFriends = switch (mutualFriendsResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    final isBlocked = switch (blockedUsersResult) {
      Ok(:final value) => value.any((user) => user.uid == targetUser.uid),
      Error(:final error) => throw error,
    };

    List<SketchPost> sketches = const [];
    if (friendship?.status == FriendshipStatus.accepted) {
      final postsResult = await sketchPostRepository.getUserPosts(
        userId: targetUser.uid,
      );
      sketches = switch (postsResult) {
        Ok(:final value) => value,
        Error(:final error) => throw error,
      };
    }

    return UserProfileState(
      user: targetUser,
      currentUserId: user.uid,
      friendship: friendship,
      mutualFriends: mutualFriends,
      sketches: sketches,
      isBlocked: isBlocked,
    );
  }

  /// 대상 친구에 대한 관심 친구 알림 설정을 토글하고 로컬 관계 상태를 갱신합니다.
  Future<void> toggleFavoriteFriend() async {
    final current = state.value;
    if (current == null || !current.isFriend) {
      return;
    }

    final friendship = current.friendship!;

    final friendshipRepository = ref.read(friendshipRepositoryProvider);
    final result = await friendshipRepository.toggleFavoriteFriend(
      currentUserId: current.currentUserId,
      targetUserId: current.user.uid,
    );
    if (!ref.mounted) {
      return;
    }

    switch (result) {
      case Ok(:final value):
        final favorites = friendship.favorites;
        final updatedFavorites = value
            ? [...favorites, current.currentUserId]
            : favorites.where((uid) => uid != current.currentUserId).toList();

        final updatedFriendship = friendship.copyWith(
          favorites: updatedFavorites,
        );

        state = AsyncData(
          current.copyWith(friendship: () => updatedFriendship),
        );
      case Error():
        break;
    }
  }
}

/// 대상 아이디([username])별 [UserProfileViewModel] 상태를 제공하는 자동 해제 패밀리 [AsyncNotifierProvider].
final userProfileViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<UserProfileViewModel, UserProfileState, String>(
      (username) => UserProfileViewModel(username),
    );
