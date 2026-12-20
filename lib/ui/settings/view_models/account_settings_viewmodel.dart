import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/dependencies.dart';
import '../../../utils/result.dart';
import '../../auth/view_models/auth_viewmodel.dart';

/// 계정 설정 화면의 연결된 인증 공급자 목록, 공급자별 이메일, 이메일 인증 여부 및 처리 상태를 보관하는 불변 상태 모델입니다.
@immutable
final class AccountSettingsState {
  /// 현재 계정에 연결된 인증 공급자 식별자 목록.
  final List<String> linkedProviders;

  /// 인증 공급자별 연결된 이메일 주소 매핑.
  final Map<String, String> providerEmails;

  /// 이메일/비밀번호 공급자의 이메일 인증 완료 여부.
  final bool isEmailVerified;

  /// 계정 연동·해제·인증 확인 작업 진행 중 여부.
  final bool isProcessing;

  const AccountSettingsState({
    this.linkedProviders = const [],
    this.providerEmails = const {},
    this.isEmailVerified = false,
    this.isProcessing = false,
  });

  /// 이메일/비밀번호 인증 수단이 연결되어 있는지 여부.
  bool get hasPassword => linkedProviders.contains('password');

  /// 이메일/비밀번호 계정에 등록된 이메일 주소.
  String? get passwordEmail => providerEmails['password'];

  /// Google 계정이 연결되어 있는지 여부.
  bool get isGoogleLinked => linkedProviders.contains('google.com');

  /// 연결된 Google 계정의 이메일 주소.
  String? get googleEmail => providerEmails['google.com'];

  /// Apple 계정이 연결되어 있는지 여부.
  bool get isAppleLinked => linkedProviders.contains('apple.com');

  /// 연결된 Apple 계정의 이메일 주소.
  String? get appleEmail => providerEmails['apple.com'];

  /// 실제 로그인 수단으로 유효하게 검증된 인증 공급자 목록.
  List<String> get verifiedLinkedProviders {
    return linkedProviders.where((String providerId) {
      if (providerId == 'password') {
        return isEmailVerified;
      }
      return true;
    }).toList();
  }

  /// 이메일 인증까지 완료된 비밀번호 인증 수단 보유 여부.
  bool get hasVerifiedPassword => verifiedLinkedProviders.contains('password');

  /// 지정된 인증 공급자([providerId])를 연동 해제할 수 있는지 여부를 반환합니다. (최소 1개 이상의 유효 인증 수단 유지)
  bool canUnlink(String providerId) {
    if (providerId == 'password' && !isEmailVerified) {
      return true;
    }

    return verifiedLinkedProviders.any(
      (String existingProviderId) => existingProviderId != providerId,
    );
  }

  AccountSettingsState copyWith({
    List<String>? linkedProviders,
    Map<String, String>? providerEmails,
    bool? isEmailVerified,
    bool? isProcessing,
  }) {
    return AccountSettingsState(
      linkedProviders: linkedProviders ?? this.linkedProviders,
      providerEmails: providerEmails ?? this.providerEmails,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isProcessing: isProcessing ?? this.isProcessing,
    );
  }
}

/// 계정 설정 화면에서 인증 수단 연동·해제, 이메일 인증 확인 및 로그아웃을 담당하는 ViewModel입니다.
final class AccountSettingsViewModel extends Notifier<AccountSettingsState> {
  // AuthRepository의 최신 공급자·인증 상태 스냅샷을 상태 모델에 동기화합니다.
  void _syncState() {
    final authRepository = ref.read(authRepositoryProvider);
    state = state.copyWith(
      linkedProviders: authRepository.linkedProviders,
      providerEmails: authRepository.providerEmails,
      isEmailVerified: authRepository.isEmailVerified,
      isProcessing: false,
    );
  }

  @override
  AccountSettingsState build() {
    ref.watch(authViewModelProvider);
    final authRepository = ref.watch(authRepositoryProvider);

    return AccountSettingsState(
      linkedProviders: authRepository.linkedProviders,
      providerEmails: authRepository.providerEmails,
      isEmailVerified: authRepository.isEmailVerified,
    );
  }

  /// 서버에서 최신 이메일 인증 여부를 재확인하고, 완료된 경우 전역 사용자 프로필을 갱신합니다.
  Future<Result<bool>> checkEmailVerification() async {
    state = state.copyWith(isProcessing: true);

    final result = await ref.read(authRepositoryProvider).checkEmailVerified();
    if (!ref.mounted) {
      return result;
    }

    switch (result) {
      case Ok(:final value):
        if (value) {
          await ref.read(authViewModelProvider.notifier).refreshCurrentUser();
          if (!ref.mounted) {
            return result;
          }
        }
        _syncState();
      case Error():
        state = state.copyWith(isProcessing: false);
    }

    return result;
  }

  /// 현재 계정에 이메일 인증 메일을 재발송합니다.
  Future<Result<void>> resendVerificationEmail() async {
    state = state.copyWith(isProcessing: true);

    final result = await ref
        .read(authRepositoryProvider)
        .resendVerificationEmail();
    if (!ref.mounted) {
      return result;
    }

    state = state.copyWith(isProcessing: false);

    return result;
  }

  /// 현재 계정에 Google 인증 수단을 연동하고 상태를 동기화합니다.
  Future<Result<bool>> linkGoogle() async {
    state = state.copyWith(isProcessing: true);

    final result = await ref.read(authRepositoryProvider).linkGoogle();
    if (!ref.mounted) {
      return result;
    }

    switch (result) {
      case Ok(value: true):
        await ref.read(authViewModelProvider.notifier).refreshCurrentUser();
        if (!ref.mounted) {
          return result;
        }
        _syncState();
      case Ok(value: false):
        break;
      case Error():
        break;
    }

    state = state.copyWith(isProcessing: false);
    return result;
  }

  /// 현재 계정에 Apple 인증 수단을 연동하고 상태를 동기화합니다.
  Future<Result<bool>> linkApple() async {
    state = state.copyWith(isProcessing: true);

    final result = await ref.read(authRepositoryProvider).linkApple();
    if (!ref.mounted) {
      return result;
    }

    switch (result) {
      case Ok(value: true):
        await ref.read(authViewModelProvider.notifier).refreshCurrentUser();
        if (!ref.mounted) {
          return result;
        }
        _syncState();
      case Ok(value: false):
        break;
      case Error():
        break;
    }

    state = state.copyWith(isProcessing: false);
    return result;
  }

  /// 현재 계정에 이메일([email]) 및 비밀번호([password]) 인증 수단을 연결합니다.
  Future<Result<void>> linkEmailAndPassword({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isProcessing: true);

    final result = await ref
        .read(authRepositoryProvider)
        .linkEmailAndPassword(email: email, password: password);
    if (!ref.mounted) {
      return result;
    }

    switch (result) {
      case Ok():
        await ref.read(authViewModelProvider.notifier).refreshCurrentUser();
        if (!ref.mounted) {
          return result;
        }
        _syncState();
      case Error():
        break;
    }

    state = state.copyWith(isProcessing: false);
    return result;
  }

  /// 지정된 인증 공급자([providerId]) 연동을 해제하고 상태를 동기화합니다.
  Future<Result<void>> unlinkProvider(String providerId) async {
    state = state.copyWith(isProcessing: true);

    final result = await ref
        .read(authRepositoryProvider)
        .unlinkProvider(providerId);
    if (!ref.mounted) {
      return result;
    }

    switch (result) {
      case Ok():
        await ref.read(authViewModelProvider.notifier).refreshCurrentUser();
        if (!ref.mounted) {
          return result;
        }
        _syncState();
      case Error():
        break;
    }

    state = state.copyWith(isProcessing: false);
    return result;
  }

  /// 현재 사용자 계정을 로그아웃합니다.
  Future<Result<void>> signOut() async {
    state = state.copyWith(isProcessing: true);

    final result = await ref.read(authViewModelProvider.notifier).signOut();
    if (!ref.mounted) {
      return result;
    }

    state = state.copyWith(isProcessing: false);
    return result;
  }
}

/// [AccountSettingsViewModel] 상태를 제공하는 자동 해제 [NotifierProvider].
final accountSettingsViewModelProvider =
    NotifierProvider.autoDispose<
      AccountSettingsViewModel,
      AccountSettingsState
    >(() {
      return AccountSettingsViewModel();
    });
