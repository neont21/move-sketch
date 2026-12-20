import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/social/recommended_user.dart';
import '../../../domain/models/social/user.dart';
import '../../../utils/exceptions.dart';
import '../../../utils/result.dart';
import '../../auth/view_models/auth_viewmodel.dart';

/// 사용자 검색 화면의 추천 친구, 검색 결과, 관계 집합 및 검색 상태를 보관하는 불변 상태 모델입니다.
@immutable
final class UserSearchState {
  /// 함께 아는 친구 기반 추천 사용자 목록.
  final List<RecommendedUser> recommendedUsers;

  /// 아이디 검색어([searchQuery])에 매칭된 사용자 요약 목록.
  final List<UserSummary> searchResults;

  /// 이미 친구 관계인 사용자 UID 집합.
  final Set<String> friendIds;

  /// 내가 친구 요청을 보낸 상태인 사용자 UID 집합.
  final Set<String> sentRequestIds;

  /// 나에게 친구 요청을 보낸 상태인 사용자 UID 집합.
  final Set<String> receivedRequestIds;

  /// 현재 입력된 검색어.
  final String searchQuery;

  /// 검색 API 요청 진행 중 여부.
  final bool isSearching;

  /// 친구 요청·수락·거절 등 액션 처리 중 여부.
  final bool isProcessing;

  const UserSearchState({
    required this.recommendedUsers,
    this.searchResults = const [],
    this.friendIds = const {},
    this.sentRequestIds = const {},
    this.receivedRequestIds = const {},
    this.searchQuery = '',
    this.isSearching = false,
    this.isProcessing = false,
  });

  UserSearchState copyWith({
    List<RecommendedUser>? recommendedUsers,
    List<UserSummary>? searchResults,
    Set<String>? friendIds,
    Set<String>? sentRequestIds,
    Set<String>? receivedRequestIds,
    String? searchQuery,
    bool? isSearching,
    bool? isProcessing,
  }) {
    return UserSearchState(
      recommendedUsers: recommendedUsers ?? this.recommendedUsers,
      searchResults: searchResults ?? this.searchResults,
      friendIds: friendIds ?? this.friendIds,
      sentRequestIds: sentRequestIds ?? this.sentRequestIds,
      receivedRequestIds: receivedRequestIds ?? this.receivedRequestIds,
      searchQuery: searchQuery ?? this.searchQuery,
      isSearching: isSearching ?? this.isSearching,
      isProcessing: isProcessing ?? this.isProcessing,
    );
  }
}

/// 친구 추천 목록 로딩, 아이디 기반 사용자 검색 및 친구 관계 집합 동기화를 담당하는 ViewModel입니다.
final class UserSearchViewModel extends AsyncNotifier<UserSearchState> {
  @override
  Future<UserSearchState> build() async {
    final user = await ref.watch(authViewModelProvider.future);
    if (user == null) {
      throw const AuthException('로그인된 사용자 세션이 없습니다.');
    }

    final friendshipRepository = ref.read(friendshipRepositoryProvider);

    final (
      recommendedResult,
      friendsResult,
      sentRequestsResult,
      receivedRequestsResult,
    ) = await (
      friendshipRepository.getRecommendedFriends(user.uid),
      friendshipRepository.getFriends(user.uid),
      friendshipRepository.getSentFriendRequests(user.uid),
      friendshipRepository.getReceivedFriendRequests(user.uid),
    ).wait;

    final recommendedUsers = switch (recommendedResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    final friendIds = switch (friendsResult) {
      Ok(:final value) => value.map((user) => user.uid).toSet(),
      Error(:final error) => throw error,
    };

    final sentRequestIds = switch (sentRequestsResult) {
      Ok(:final value) => value.map((user) => user.uid).toSet(),
      Error(:final error) => throw error,
    };

    final receivedRequestIds = switch (receivedRequestsResult) {
      Ok(:final value) => value.map((user) => user.uid).toSet(),
      Error(:final error) => throw error,
    };

    return UserSearchState(
      friendIds: friendIds,
      recommendedUsers: recommendedUsers,
      sentRequestIds: sentRequestIds,
      receivedRequestIds: receivedRequestIds,
    );
  }

  /// 검색어([query])로 사용자를 조회하며, 빈 문자열이면 검색 결과 상태를 초기화합니다.
  Future<Result<void>> search(String query) async {
    final current = state.value;
    if (current == null) {
      return const Result.ok(null);
    }

    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      state = AsyncData(
        current.copyWith(
          searchQuery: '',
          searchResults: const [],
          isSearching: false,
        ),
      );
      return const Result.ok(null);
    }

    final user = await ref.read(authViewModelProvider.future);
    if (!ref.mounted) {
      return const Result.ok(null);
    }
    if (user == null) {
      return const Result.error(AuthException('로그인된 사용자 세션이 없습니다.'));
    }

    state = AsyncData(
      current.copyWith(searchQuery: trimmed, isSearching: true),
    );

    final userRepository = ref.read(userRepositoryProvider);
    final result = await userRepository.searchUsers(
      currentUserId: user.uid,
      query: trimmed,
    );
    if (!ref.mounted) {
      return const Result.ok(null);
    }

    switch (result) {
      case Ok(:final value):
        state = AsyncData(
          current.copyWith(
            searchQuery: trimmed,
            searchResults: value,
            isSearching: false,
          ),
        );
        return const Result.ok(null);
      case Error(:final error):
        state = AsyncData(current.copyWith(isSearching: false));
        return Result.error(error);
    }
  }

  /// 친구·요청·추천 목록을 서버에서 다시 조회해 버튼 표시용 관계 집합을 최신화합니다.
  Future<void> refreshFriendshipStatus() async {
    final current = state.value;
    if (current == null) {
      return;
    }

    final user = await ref.read(authViewModelProvider.future);
    if (!ref.mounted || user == null) {
      return;
    }

    final friendshipRepository = ref.read(friendshipRepositoryProvider);

    final (
      recommendedResult,
      friendsResult,
      sentRequestsResult,
      receivedRequestsResult,
    ) = await (
      friendshipRepository.getRecommendedFriends(user.uid),
      friendshipRepository.getFriends(user.uid),
      friendshipRepository.getSentFriendRequests(user.uid),
      friendshipRepository.getReceivedFriendRequests(user.uid),
    ).wait;

    if (!ref.mounted) {
      return;
    }

    final recommendedUsers = switch (recommendedResult) {
      Ok(:final value) => value,
      Error() => current.recommendedUsers,
    };

    final friendIds = switch (friendsResult) {
      Ok(:final value) => value.map((target) => target.uid).toSet(),
      Error() => current.friendIds,
    };

    final sentRequestIds = switch (sentRequestsResult) {
      Ok(:final value) => value.map((target) => target.uid).toSet(),
      Error() => current.sentRequestIds,
    };

    final receivedRequestIds = switch (receivedRequestsResult) {
      Ok(:final value) => value.map((target) => target.uid).toSet(),
      Error() => current.receivedRequestIds,
    };

    state = AsyncData(
      current.copyWith(
        recommendedUsers: recommendedUsers,
        friendIds: friendIds,
        sentRequestIds: sentRequestIds,
        receivedRequestIds: receivedRequestIds,
      ),
    );
  }
}

/// [UserSearchViewModel] 상태를 제공하는 자동 해제 [AsyncNotifierProvider].
final userSearchViewModelProvider =
    AsyncNotifierProvider.autoDispose<UserSearchViewModel, UserSearchState>(() {
      return UserSearchViewModel();
    });
