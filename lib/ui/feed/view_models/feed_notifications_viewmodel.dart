import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../domain/models/social/app_notification.dart';
import '../../../utils/exceptions.dart';
import '../../../utils/result.dart';
import '../../auth/view_models/auth_viewmodel.dart';

/// 피드 알림 목록 화면의 알림 리스트와 일괄 처리 상태를 보관하는 불변 상태 모델입니다.
@immutable
final class FeedNotificationsState {
  /// 조회된 인앱 알림 목록.
  final List<AppNotification> notifications;

  /// 모두 읽음 또는 읽은 알림 삭제 등 일괄 작업 진행 중 여부.
  final bool isProcessing;

  const FeedNotificationsState({
    required this.notifications,
    this.isProcessing = false,
  });

  FeedNotificationsState copyWith({
    List<AppNotification>? notifications,
    bool? isProcessing,
  }) {
    return FeedNotificationsState(
      notifications: notifications ?? this.notifications,
      isProcessing: isProcessing ?? this.isProcessing,
    );
  }
}

/// 피드 탭 내 인앱 알림 목록 조회, 읽음 처리 및 삭제를 담당하는 ViewModel입니다.
final class FeedNotificationsViewModel
    extends AsyncNotifier<FeedNotificationsState> {
  @override
  Future<FeedNotificationsState> build() async {
    final user = await ref.watch(authViewModelProvider.future);
    if (user == null) {
      throw const AuthException('로그인된 사용자 세션이 없습니다.');
    }

    final notificationRepository = ref.read(notificationRepositoryProvider);
    final result = await notificationRepository.getNotifications(
      currentUserId: user.uid,
    );

    switch (result) {
      case Ok(:final value):
        return FeedNotificationsState(notifications: value);
      case Error(:final error):
        throw error;
    }
  }

  /// 지정된 알림([notificationId])을 낙관적으로 읽음 처리하고, 실패 시 이전 상태로 복구합니다.
  Future<Result<void>> markAsRead(String notificationId) async {
    final current = state.value;
    if (current == null) {
      return const Result.ok(null);
    }

    final updated = current.notifications.map((notification) {
      if (notification.id == notificationId) {
        return notification.markAsRead();
      } else {
        return notification;
      }
    }).toList();

    state = AsyncData(current.copyWith(notifications: updated));

    final notificationRepository = ref.read(notificationRepositoryProvider);
    final result = await notificationRepository.markAsRead(notificationId);
    if (!ref.mounted) {
      return result;
    }

    switch (result) {
      case Ok():
        return const Result.ok(null);
      case Error(:final error):
        state = AsyncData(current);
        return Result.error(error);
    }
  }

  /// 현재 사용자의 모든 안 읽은 알림을 일괄 읽음 처리합니다.
  Future<Result<void>> markAllAsRead() async {
    final current = state.value;
    if (current == null) {
      return const Result.ok(null);
    }

    final user = await ref.read(authViewModelProvider.future);
    if (!ref.mounted) {
      return const Result.ok(null);
    }
    if (user == null) {
      return const Result.error(AuthException('로그인된 사용자 세션이 없습니다.'));
    }

    state = AsyncData(current.copyWith(isProcessing: true));

    final notificationRepository = ref.read(notificationRepositoryProvider);
    final result = await notificationRepository.markAllAsRead(user.uid);
    if (!ref.mounted) {
      return result;
    }

    switch (result) {
      case Ok():
        final updated = current.notifications
            .map((notification) => notification.markAsRead())
            .toList();

        state = AsyncData(
          current.copyWith(notifications: updated, isProcessing: false),
        );

        return const Result.ok(null);
      case Error(:final error):
        state = AsyncData(current.copyWith(isProcessing: false));
        return Result.error(error);
    }
  }

  /// 지정된 알림([notificationId])을 낙관적으로 삭제하고, 실패 시 이전 상태로 복구합니다.
  Future<Result<void>> deleteNotification(String notificationId) async {
    final current = state.value;
    if (current == null) {
      return const Result.ok(null);
    }

    final updated = current.notifications
        .where((notification) => notification.id != notificationId)
        .toList();

    state = AsyncData(current.copyWith(notifications: updated));

    final notificationRepository = ref.read(notificationRepositoryProvider);
    final result = await notificationRepository.deleteNotification(
      notificationId,
    );
    if (!ref.mounted) {
      return result;
    }

    switch (result) {
      case Ok():
        return const Result.ok(null);
      case Error(:final error):
        state = AsyncData(current);
        return Result.error(error);
    }
  }

  /// 이미 읽음 처리된 알림들을 서버와 로컬 상태에서 일괄 삭제합니다.
  Future<Result<void>> deleteReadNotifications() async {
    final current = state.value;
    if (current == null) {
      return const Result.ok(null);
    }

    final user = await ref.read(authViewModelProvider.future);
    if (!ref.mounted) {
      return const Result.ok(null);
    }
    if (user == null) {
      return const Result.error(AuthException('로그인된 사용자 세션이 없습니다.'));
    }

    state = AsyncData(current.copyWith(isProcessing: true));

    final notificationRepository = ref.read(notificationRepositoryProvider);
    final result = await notificationRepository.deleteReadNotifications(
      user.uid,
    );
    if (!ref.mounted) {
      return result;
    }

    switch (result) {
      case Ok():
        final updated = current.notifications
            .where((notification) => !notification.isRead)
            .toList();

        state = AsyncData(
          current.copyWith(notifications: updated, isProcessing: false),
        );
        return const Result.ok(null);
      case Error(:final error):
        state = AsyncData(current.copyWith(isProcessing: false));
        return Result.error(error);
    }
  }
}

/// [FeedNotificationsViewModel] 상태를 제공하는 자동 해제 [AsyncNotifierProvider].
final feedNotificationsViewModelProvider =
    AsyncNotifierProvider.autoDispose<
      FeedNotificationsViewModel,
      FeedNotificationsState
    >(() {
      return FeedNotificationsViewModel();
    });

/// 현재 사용자의 안 읽은 알림 존재 여부를 실시간 구독하는 자동 해제 [StreamProvider].
final hasUnreadNotificationsProvider = StreamProvider.autoDispose<bool>((
  ref,
) async* {
  final user = await ref.watch(authViewModelProvider.future);
  if (user == null) {
    yield false;
    return;
  }

  final notificationRepository = ref.read(notificationRepositoryProvider);
  yield* notificationRepository.watchHasUnreadNotifications(user.uid);
});
