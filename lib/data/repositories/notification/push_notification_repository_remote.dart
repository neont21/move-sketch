import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../../utils/exceptions.dart';
import '../../../utils/result.dart';
import '../../services/remote/firebase_messaging_service.dart';
import '../../services/remote/firestore/user_service.dart';
import '../common/firebase_exception_mapper.dart';
import 'push_notification_repository.dart';

/// [FirebaseMessagingService]와 [UserService]를 조합하여 FCM 푸시 알림 및 기기 토큰을 관리하는 [PushNotificationRepository] 구현체입니다.
final class PushNotificationRepositoryRemote
    implements PushNotificationRepository {
  /// Firebase Cloud Messaging 래퍼 서비스.
  final FirebaseMessagingService firebaseMessagingService;

  /// 사용자 문서의 FCM 토큰 갱신을 위한 Firestore 서비스.
  final UserService userService;

  StreamSubscription<String>? _tokenRefreshSubscription;

  PushNotificationRepositoryRemote({
    required this.firebaseMessagingService,
    required this.userService,
  });

  @override
  Stream<RemoteMessage> get onMessage => firebaseMessagingService.onMessage;

  @override
  Stream<RemoteMessage> get onMessageOpenedApp =>
      firebaseMessagingService.onMessageOpenedApp;

  @override
  Future<RemoteMessage?> getInitialMessage() =>
      firebaseMessagingService.getInitialMessage();

  @override
  Future<Result<void>> initializePushNotifications(String userId) async {
    try {
      final settings = await firebaseMessagingService.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        return const Result.ok(null);
      }

      await firebaseMessagingService.setForegroundOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      firebaseMessagingService.registerBackgroundHandler();

      // lib/data/repositories/notification/push_notification_repository_remote.dart (58~90번째 줄 수정)
      await _tokenRefreshSubscription?.cancel();
      _tokenRefreshSubscription = firebaseMessagingService.onRegistered.listen((
        installationId,
      ) async {
        FirebaseCrashlytics.instance.log('FCM 등록(FID) 이벤트 수신');
        await _handleTokenRefresh(userId: userId, token: installationId);
      });

      final bool isApplePlatform =
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS;
      if (isApplePlatform) {
        final apnsToken = await _waitForApnsToken();
        if (apnsToken == null) {
          FirebaseCrashlytics.instance.log(
            'APNs 기기 토큰이 아직 준비되지 않았습니다 (시뮬레이터 환경이거나 APNs 등록 지연). '
            '추후 등록 완료 스트림(onRegistered)을 통해 동기화됩니다.',
          );
          return const Result.ok(null);
        }
      }

      await firebaseMessagingService.register();
      FirebaseCrashlytics.instance.log('FCM 인스턴스 등록(FID) 요청 완료');

      return const Result.ok(null);
    } on FirebaseException catch (e) {
      if (e.code == 'apns-token-not-set') {
        FirebaseCrashlytics.instance.log(
          'FCM 초기화 중 APNs 토큰 미수신 예외 발생하여 onRegistered를 통해 동기화를 대기합니다.',
        );
        return const Result.ok(null);
      }
      return Result.error(
        e.toAppException(defaultMessage: '푸시 알림 초기화 중 오류가 발생했습니다.'),
      );
    } catch (e) {
      return Result.error(
        DatabaseException('푸시 알림 초기화 중 오류가 발생했습니다.', cause: e),
      );
    }
  }

  // Apple 플랫폼에서 APNs 토큰 발급 지연을 고려해 최대 3초간 재시도하며 대기합니다.
  Future<String?> _waitForApnsToken() async {
    String? apnsToken = await firebaseMessagingService.getAPNSToken();
    int retryCount = 0;
    while (apnsToken == null && retryCount < 3) {
      await Future<void>.delayed(const Duration(seconds: 1));
      apnsToken = await firebaseMessagingService.getAPNSToken();
      retryCount++;
    }
    return apnsToken;
  }

  // FCM 토큰 갱신 시 Firestore 동기화를 시도하고, 실패 시 비치명적 오류로 Crashlytics에 기록합니다.
  Future<void> _handleTokenRefresh({
    required String userId,
    required String token,
  }) async {
    try {
      await userService.updateFcmToken(uid: userId, fcmToken: token);
    } catch (error, stackTrace) {
      FirebaseCrashlytics.instance.recordError(
        error,
        stackTrace,
        reason: 'FCM 토큰 갱신 시 Firestore 저장 실패 (userId: $userId)',
        fatal: false,
      );
    }
  }

  @override
  Future<Result<void>> clearPushToken(String userId) async {
    await _tokenRefreshSubscription?.cancel();
    _tokenRefreshSubscription = null;

    try {
      await userService.updateFcmToken(uid: userId, fcmToken: null);
      await firebaseMessagingService.unregister();

      return const Result.ok(null);
    } on FirebaseException catch (e) {
      return Result.error(
        e.toAppException(defaultMessage: '푸시 토큰 삭제 중 오류가 발생했습니다.'),
      );
    } catch (e) {
      return Result.error(
        DatabaseException('푸시 토큰 삭제 중 오류가 발생했습니다.', cause: e),
      );
    }
  }

  @override
  void dispose() {
    _tokenRefreshSubscription?.cancel();
  }
}
