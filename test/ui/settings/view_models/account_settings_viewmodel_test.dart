import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:move_sketch/config/dependencies.dart';
import 'package:move_sketch/data/repositories/auth/auth_repository.dart';
import 'package:move_sketch/data/repositories/notification/push_notification_repository.dart';
import 'package:move_sketch/data/repositories/session/session_repository.dart';
import 'package:move_sketch/data/repositories/user/user_repository.dart';
import 'package:move_sketch/domain/models/social/user.dart';
import 'package:move_sketch/ui/auth/view_models/auth_viewmodel.dart';
import 'package:move_sketch/ui/settings/view_models/account_settings_viewmodel.dart';
import 'package:move_sketch/utils/exceptions.dart';
import 'package:move_sketch/utils/result.dart';

import '../../../helpers/firebase_test_helper.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockUserRepository extends Mock implements UserRepository {}

class MockPushNotificationRepository extends Mock
    implements PushNotificationRepository {}

class MockSessionRepository extends Mock implements SessionRepository {}

void main() {
  late MockAuthRepository mockAuthRepository;
  late MockUserRepository mockUserRepository;
  late MockPushNotificationRepository mockPushNotificationRepository;
  late MockSessionRepository mockSessionRepository;
  late ProviderContainer container;

  final testUser = User(
    uid: 'user-1',
    username: 'runner01',
    email: 'runner01@example.com',
    nickname: '러너',
    createdAt: DateTime.utc(2026, 4, 1),
  );

  ProviderContainer createContainer() {
    return ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        authRepositoryProvider.overrideWithValue(mockAuthRepository),
        userRepositoryProvider.overrideWithValue(mockUserRepository),
        pushNotificationRepositoryProvider.overrideWithValue(
          mockPushNotificationRepository,
        ),
        sessionRepositoryProvider.overrideWithValue(mockSessionRepository),
      ],
    );
  }

  setUpAll(() async {
    await setupFirebaseTestMocks();
  });

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    mockUserRepository = MockUserRepository();
    mockPushNotificationRepository = MockPushNotificationRepository();
    mockSessionRepository = MockSessionRepository();

    when(
      () => mockAuthRepository.authStateChanges,
    ).thenAnswer((_) => const Stream.empty());
    when(() => mockAuthRepository.currentUid).thenReturn('user-1');
    when(
      () => mockAuthRepository.linkedProviders,
    ).thenReturn(['password', 'google.com']);
    when(() => mockAuthRepository.providerEmails).thenReturn({
      'password': 'runner01@example.com',
      'google.com': 'runner.gmail@gmail.com',
    });
    when(() => mockAuthRepository.isEmailVerified).thenReturn(false);

    when(
      () => mockUserRepository.getCurrentUserProfile(),
    ).thenAnswer((_) async => Result.ok(testUser));
    when(
      () => mockPushNotificationRepository.initializePushNotifications(any()),
    ).thenAnswer((_) async => const Result.ok(null));
    when(
      () => mockPushNotificationRepository.clearPushToken(any()),
    ).thenAnswer((_) async => const Result.ok(null));
    when(
      () => mockPushNotificationRepository.onMessage,
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => mockPushNotificationRepository.onMessageOpenedApp,
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => mockPushNotificationRepository.getInitialMessage(),
    ).thenAnswer((_) async => null);

    container = createContainer();
  });

  tearDown(() {
    container.dispose();
  });

  group('AccountSettingsState 유효 수단 및 연동 해제 가능 여부 검증', () {
    test('미인증 password는 유효 수단에서 제외되고 단독으로도 해제 가능하다', () {
      const state = AccountSettingsState(
        linkedProviders: ['password'],
        providerEmails: {'password': 'a@b.com'},
        isEmailVerified: false,
      );

      expect(state.hasPassword, isTrue);
      expect(state.hasVerifiedPassword, isFalse);
      expect(state.verifiedLinkedProviders, isEmpty);
      expect(state.canUnlink('password'), isTrue);
    });

    test('유효 인증 수단이 1개뿐이면 해제 불가하고 2개 이상이면 다른 수단을 해제할 수 있다', () {
      const singleVerified = AccountSettingsState(
        linkedProviders: ['google.com'],
        isEmailVerified: false,
      );
      expect(singleVerified.canUnlink('google.com'), isFalse);

      const multiVerified = AccountSettingsState(
        linkedProviders: ['password', 'google.com'],
        isEmailVerified: true,
      );
      expect(multiVerified.hasVerifiedPassword, isTrue);
      expect(multiVerified.canUnlink('password'), isTrue);
      expect(multiVerified.canUnlink('google.com'), isTrue);
    });
  });

  group('AccountSettingsViewModel 상태 전이 및 연동 제어', () {
    test('build 시 AuthRepository의 공급자 및 이메일 인증 상태를 반영한다', () async {
      final sub = container.listen(accountSettingsViewModelProvider, (_, _) {});
      await container.read(authViewModelProvider.future);

      final state = sub.read();
      expect(state.linkedProviders, ['password', 'google.com']);
      expect(state.passwordEmail, 'runner01@example.com');
      expect(state.googleEmail, 'runner.gmail@gmail.com');
      expect(state.isEmailVerified, isFalse);
      expect(state.isProcessing, isFalse);
      sub.close();
    });

    test(
      'checkEmailVerification 성공(true) 시 프로필을 새로고침하고 인증 상태를 동기화한다',
      () async {
        final sub = container.listen(
          accountSettingsViewModelProvider,
          (_, _) {},
        );
        await container.read(authViewModelProvider.future);

        when(() => mockAuthRepository.checkEmailVerified()).thenAnswer((
          _,
        ) async {
          when(() => mockAuthRepository.isEmailVerified).thenReturn(true);
          return const Result.ok(true);
        });

        final result = await container
            .read(accountSettingsViewModelProvider.notifier)
            .checkEmailVerification();

        expect(result, isA<Ok<bool>>());
        expect(sub.read().isEmailVerified, isTrue);
        expect(sub.read().isProcessing, isFalse);
        verify(() => mockUserRepository.getCurrentUserProfile()).called(2);
        sub.close();
      },
    );

    test('resendVerificationEmail은 AuthRepository에 위임하고 처리 상태를 해제한다', () async {
      final sub = container.listen(accountSettingsViewModelProvider, (_, _) {});
      await container.read(authViewModelProvider.future);
      when(
        () => mockAuthRepository.resendVerificationEmail(),
      ).thenAnswer((_) async => const Result.ok(null));

      final result = await container
          .read(accountSettingsViewModelProvider.notifier)
          .resendVerificationEmail();

      expect(result, isA<Ok<void>>());
      expect(sub.read().isProcessing, isFalse);
      verify(() => mockAuthRepository.resendVerificationEmail()).called(1);
      sub.close();
    });

    test('linkApple 및 unlinkProvider 성공 시 공급자 목록을 최신 스냅샷으로 갱신한다', () async {
      final sub = container.listen(accountSettingsViewModelProvider, (_, _) {});
      await container.read(authViewModelProvider.future);
      final notifier = container.read(
        accountSettingsViewModelProvider.notifier,
      );

      when(() => mockAuthRepository.linkApple()).thenAnswer((_) async {
        when(
          () => mockAuthRepository.linkedProviders,
        ).thenReturn(['password', 'google.com', 'apple.com']);
        when(() => mockAuthRepository.providerEmails).thenReturn({
          'password': 'runner01@example.com',
          'google.com': 'runner.gmail@gmail.com',
          'apple.com': 'runner@privaterelay.appleid.com',
        });
        return const Result.ok(true);
      });

      final linkResult = await notifier.linkApple();
      expect(linkResult, isA<Ok<bool>>());
      expect(sub.read().isAppleLinked, isTrue);
      expect(sub.read().appleEmail, 'runner@privaterelay.appleid.com');

      when(() => mockAuthRepository.unlinkProvider('google.com')).thenAnswer((
        _,
      ) async {
        when(
          () => mockAuthRepository.linkedProviders,
        ).thenReturn(['password', 'apple.com']);
        return const Result.ok(null);
      });

      final unlinkResult = await notifier.unlinkProvider('google.com');
      expect(unlinkResult, isA<Ok<void>>());
      expect(sub.read().isGoogleLinked, isFalse);
      expect(sub.read().isProcessing, isFalse);
      sub.close();
    });

    test(
      'linkEmailAndPassword 실패 시 Error를 반환하고 isProcessing을 false로 복구한다',
      () async {
        final sub = container.listen(
          accountSettingsViewModelProvider,
          (_, _) {},
        );
        await container.read(authViewModelProvider.future);

        when(
          () => mockAuthRepository.linkEmailAndPassword(
            email: 'new@example.com',
            password: 'password123',
          ),
        ).thenAnswer(
          (_) async => const Result.error(AuthException('이미 가입된 이메일입니다.')),
        );

        final result = await container
            .read(accountSettingsViewModelProvider.notifier)
            .linkEmailAndPassword(
              email: 'new@example.com',
              password: 'password123',
            );

        expect(result, isA<Error<void>>());
        expect(sub.read().isProcessing, isFalse);
        sub.close();
      },
    );

    test('signOut은 AuthViewModel.signOut을 호출하고 처리 상태를 해제한다', () async {
      final sub = container.listen(accountSettingsViewModelProvider, (_, _) {});
      await container.read(authViewModelProvider.future);
      when(
        () => mockAuthRepository.signOut(),
      ).thenAnswer((_) async => const Result.ok(null));

      final result = await container
          .read(accountSettingsViewModelProvider.notifier)
          .signOut();

      expect(result, isA<Ok<void>>());
      expect(sub.read().isProcessing, isFalse);
      verify(() => mockAuthRepository.signOut()).called(1);
      sub.close();
    });
  });
}
