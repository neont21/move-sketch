import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/social/sketch_post.dart';
import '../../../domain/models/social/user.dart';
import '../../../utils/exceptions.dart';
import '../../../utils/result.dart';
import '../../auth/view_models/auth_viewmodel.dart';

/// 내 프로필 탭에 표시할 사용자 정보, 친구 수, 작성한 스케치 목록 및 처리 상태를 보관하는 불변 상태 모델입니다.
@immutable
final class MyProfileState {
  /// 현재 로그인된 사용자 프로필 정보.
  final User user;

  /// 현재 사용자의 총 친구 수.
  final int friendCount;

  /// 현재 사용자가 피드에 공유한 스케치 게시물 목록.
  final List<SketchPost> sketches;

  /// 프로필 수정 등 비동기 작업 진행 중 여부.
  final bool isProcessing;

  const MyProfileState({
    required this.user,
    this.friendCount = 0,
    this.sketches = const [],
    this.isProcessing = false,
  });

  MyProfileState copyWith({
    User? user,
    int? friendCount,
    List<SketchPost>? sketches,
    bool? isProcessing,
  }) {
    return MyProfileState(
      user: user ?? this.user,
      friendCount: friendCount ?? this.friendCount,
      sketches: sketches ?? this.sketches,
      isProcessing: isProcessing ?? this.isProcessing,
    );
  }
}

/// 나 탭의 내 프로필 정보, 친구 수 및 내가 공유한 스케치 게시물 목록을 불러오는 ViewModel입니다.
final class MyProfileViewModel extends AsyncNotifier<MyProfileState> {
  @override
  Future<MyProfileState> build() async {
    final currentUser = await ref.watch(authViewModelProvider.future);
    if (currentUser == null) {
      throw const AuthException('로그인된 사용자 세션이 없습니다.');
    }

    final friendshipRepository = ref.read(friendshipRepositoryProvider);
    final sketchPostRepository = ref.read(sketchPostRepositoryProvider);

    final (friendsResult, sketchResult) = await (
      friendshipRepository.getFriends(currentUser.uid),
      sketchPostRepository.getUserPosts(userId: currentUser.uid),
    ).wait;

    final int friendCount = switch (friendsResult) {
      Ok(:final value) => value.length,
      Error(:final error) => throw error,
    };

    final List<SketchPost> sketches = switch (sketchResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    return MyProfileState(
      user: currentUser,
      friendCount: friendCount,
      sketches: sketches,
    );
  }
}

/// [MyProfileViewModel] 상태를 제공하는 자동 해제 [AsyncNotifierProvider].
final myProfileViewModelProvider =
    AsyncNotifierProvider.autoDispose<MyProfileViewModel, MyProfileState>(() {
      return MyProfileViewModel();
    });
