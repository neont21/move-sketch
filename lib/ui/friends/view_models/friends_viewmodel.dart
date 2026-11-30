import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/social/user.dart';
import '../../../utils/exceptions.dart';
import '../../../utils/result.dart';
import '../../auth/view_models/auth_viewmodel.dart';

/// 친구 목록 화면의 현재 친구 리스트, 받은 친구 요청 목록 및 처리 상태를 보관하는 불변 상태 모델입니다.
@immutable
final class FriendsState {
  /// 현재 친구 관계를 맺은 사용자 요약 목록.
  final List<UserSummary> friends;

  /// 다른 사용자로부터 받은 대기 중인 친구 요청 목록.
  final List<UserSummary> receivedRequests;

  /// 친구 수락·거절·삭제 등 액션 진행 중 여부.
  final bool isProcessing;

  const FriendsState({
    required this.friends,
    required this.receivedRequests,
    this.isProcessing = false,
  });

  FriendsState copyWith({
    List<UserSummary>? friends,
    List<UserSummary>? receivedRequests,
    bool? isProcessing,
  }) {
    return FriendsState(
      friends: friends ?? this.friends,
      receivedRequests: receivedRequests ?? this.receivedRequests,
      isProcessing: isProcessing ?? this.isProcessing,
    );
  }
}

/// 친구 목록과 받은 친구 요청 목록을 병렬로 불러오는 ViewModel입니다.
final class FriendsViewModel extends AsyncNotifier<FriendsState> {
  @override
  Future<FriendsState> build() async {
    final user = await ref.watch(authViewModelProvider.future);
    if (user == null) {
      throw const AuthException('로그인된 사용자 세션이 없습니다.');
    }

    final friendshipRepository = ref.watch(friendshipRepositoryProvider);

    final (friendsResult, requestsResult) = await (
      friendshipRepository.getFriends(user.uid),
      friendshipRepository.getReceivedFriendRequests(user.uid),
    ).wait;

    final List<UserSummary> friends = switch (friendsResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    final List<UserSummary> requests = switch (requestsResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    return FriendsState(friends: friends, receivedRequests: requests);
  }
}

/// [FriendsViewModel] 상태를 제공하는 자동 해제 [AsyncNotifierProvider].
final friendsViewModelProvider =
    AsyncNotifierProvider.autoDispose<FriendsViewModel, FriendsState>(() {
      return FriendsViewModel();
    });
