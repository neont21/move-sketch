import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/social/user.dart';
import '../../../utils/exceptions.dart';
import '../../../utils/result.dart';
import '../../auth/view_models/auth_viewmodel.dart';

/// 설정 > 차단한 사용자 관리 화면에서 현재 사용자가 차단한 사용자 목록을 조회하는 ViewModel입니다.
final class BlockedUsersViewModel extends AsyncNotifier<List<UserSummary>> {
  @override
  Future<List<UserSummary>> build() async {
    final currentUser = await ref.watch(authViewModelProvider.future);
    if (currentUser == null) {
      throw const AuthException('로그인된 사용자 세션이 없습니다.');
    }

    final friendshipRepository = ref.read(friendshipRepositoryProvider);
    final result = await friendshipRepository.getBlockedUsers(currentUser.uid);

    return switch (result) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };
  }
}

/// [BlockedUsersViewModel] 상태를 제공하는 자동 해제 [AsyncNotifierProvider].
final blockedUsersViewModelProvider =
    AsyncNotifierProvider.autoDispose<BlockedUsersViewModel, List<UserSummary>>(
      () => BlockedUsersViewModel(),
    );
