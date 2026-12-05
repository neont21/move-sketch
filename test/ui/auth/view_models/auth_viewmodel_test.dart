import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:move_sketch/config/dependencies.dart';
import 'package:move_sketch/data/repositories/auth/auth_repository.dart';
import 'package:move_sketch/data/repositories/notification/push_notification_repository.dart';
import 'package:move_sketch/data/repositories/session/session_repository.dart';
import 'package:move_sketch/data/repositories/user/user_repository.dart';
import 'package:move_sketch/domain/models/enums/character_type.dart';
import 'package:move_sketch/domain/models/social/social_auth_result.dart';
import 'package:move_sketch/domain/models/social/user.dart';
import 'package:move_sketch/ui/auth/view_models/auth_viewmodel.dart';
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
  late StreamController<String?> authStateController;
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
    authStateController = StreamController<String?>.broadcast();

    when(
      () => mockAuthRepository.authStateChanges,
    ).thenAnswer((_) => authStateController.stream);
    when(() => mockAuthRepository.currentUid).thenReturn(null);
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

  tearDown(() async {
    container.dispose();
    await authStateController.close();
  });

  group('build (초기 인증 상태 로드)', () {
    test('로그인된 UID가 없으면 null 상태로 초기화된다', () async {
      final user = await container.read(authViewModelProvider.future);

      expect(user, isNull);
      verifyNever(() => mockUserRepository.getCurrentUserProfile());
    });

    test('로그인된 UID가 있으면 프로필을 조회하고 푸시 알림을 초기화한다', () async {
      when(() => mockAuthRepository.currentUid).thenReturn('user-1');
      when(
        () => mockUserRepository.getCurrentUserProfile(),
      ).thenAnswer((_) async => Result.ok(testUser));

      final user = await container.read(authViewModelProvider.future);

      expect(user, testUser);
      verify(
        () => mockPushNotificationRepository.initializePushNotifications(
          'user-1',
        ),
      ).called(1);
    });

    test('프로필 조회가 Error를 반환하면 AsyncError 상태로 전이한다', () async {
      when(() => mockAuthRepository.currentUid).thenReturn('user-1');
      when(() => mockUserRepository.getCurrentUserProfile()).thenAnswer(
        (_) async => const Result.error(NetworkException('네트워크 오류')),
      );

      final sub = container.listen(authViewModelProvider, (_, _) {});
      await pumpEventQueue();

      expect(sub.read(), isA<AsyncError<User?>>());
      sub.close();
    });
  });

  group('signIn & signUp', () {
    test(
      'signIn 성공 시 AsyncData(user)로 전이하고 실패 시 AsyncData(null)로 복귀한다',
      () async {
        await container.read(authViewModelProvider.future);
        final notifier = container.read(authViewModelProvider.notifier);

        when(
          () => mockAuthRepository.signInWithUsername(
            username: 'runner01',
            password: 'password123',
          ),
        ).thenAnswer((_) async => Result.ok(testUser));

        final okResult = await notifier.signIn(
          username: 'runner01',
          password: 'password123',
        );

        expect(okResult, isA<Ok<User>>());
        expect(container.read(authViewModelProvider).value, testUser);

        when(
          () => mockAuthRepository.signInWithUsername(
            username: 'runner01',
            password: 'wrong',
          ),
        ).thenAnswer(
          (_) async => const Result.error(AuthException('비밀번호가 올바르지 않습니다.')),
        );

        final errorResult = await notifier.signIn(
          username: 'runner01',
          password: 'wrong',
        );

        expect(errorResult, isA<Error<User>>());
        expect(
          container.read(authViewModelProvider),
          const AsyncData<User?>(null),
        );
      },
    );

    test('로딩 중 중복 signIn 요청은 ValidationException을 반환한다', () async {
      await container.read(authViewModelProvider.future);
      final completer = Completer<Result<User>>();
      when(
        () => mockAuthRepository.signInWithUsername(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) => completer.future);

      final notifier = container.read(authViewModelProvider.notifier);
      final pendingFuture = notifier.signIn(
        username: 'runner01',
        password: 'password123',
      );
      final duplicateResult = await notifier.signIn(
        username: 'runner01',
        password: 'password123',
      );

      switch (duplicateResult) {
        case Ok<User>():
          fail('예상치 못한 Ok 결과');
        case Error<User>(:final error):
          expect(error, isA<ValidationException>());
      }

      completer.complete(Result.ok(testUser));
      await pendingFuture;
    });

    test('signUp 실패 시 AsyncError 상태로 전이한다', () async {
      await container.read(authViewModelProvider.future);
      when(
        () => mockAuthRepository.signUpWithUsername(
          username: 'runner01',
          nickname: '러너',
          email: 'runner01@example.com',
          password: 'password123',
          selectedCharacter: CharacterType.bear,
        ),
      ).thenAnswer(
        (_) async => const Result.error(AuthException('이미 가입된 이메일입니다.')),
      );

      final result = await container
          .read(authViewModelProvider.notifier)
          .signUp(
            username: 'runner01',
            nickname: '러너',
            email: 'runner01@example.com',
            password: 'password123',
          );

      expect(result, isA<Error<User>>());
      expect(container.read(authViewModelProvider), isA<AsyncError<User?>>());
    });
  });

  group('소셜 로그인 및 온보딩', () {
    test(
      'signInWithGoogle은 SocialAuthSuccess, NeedsOnboarding, Canceled에 따라 상태를 전이한다',
      () async {
        await container.read(authViewModelProvider.future);
        final notifier = container.read(authViewModelProvider.notifier);

        when(
          () => mockAuthRepository.signInWithGoogle(),
        ).thenAnswer((_) async => Result.ok(SocialAuthSuccess(testUser)));

        await notifier.signInWithGoogle();
        expect(container.read(authViewModelProvider).value, testUser);

        when(() => mockAuthRepository.signInWithGoogle()).thenAnswer(
          (_) async =>
              const Result.ok(SocialAuthNeedsOnboarding(uid: 'new-uid')),
        );

        await notifier.signInWithGoogle();
        expect(
          container.read(authViewModelProvider),
          const AsyncData<User?>(null),
        );

        when(
          () => mockAuthRepository.signInWithGoogle(),
        ).thenAnswer((_) async => const Result.ok(SocialAuthCanceled()));

        await notifier.signInWithGoogle();
        expect(
          container.read(authViewModelProvider),
          const AsyncData<User?>(null),
        );
      },
    );

    test('completeSocialSignUp 성공 시 AsyncData(user)로 전이한다', () async {
      await container.read(authViewModelProvider.future);
      when(
        () => mockAuthRepository.completeSocialSignUp(
          username: 'runner01',
          nickname: '러너',
          selectedCharacter: CharacterType.cat,
        ),
      ).thenAnswer((_) async => Result.ok(testUser));

      final result = await container
          .read(authViewModelProvider.notifier)
          .completeSocialSignUp(
            username: 'runner01',
            nickname: '러너',
            selectedCharacter: CharacterType.cat,
          );

      expect(result, isA<Ok<User>>());
      expect(container.read(authViewModelProvider).value, testUser);
    });
  });

  group('signOut & deleteAccount & authStateChanges', () {
    test('signOut 성공 시 FCM 토큰을 해제하고 상태를 null로 전이한다', () async {
      when(() => mockAuthRepository.currentUid).thenReturn('user-1');
      when(
        () => mockUserRepository.getCurrentUserProfile(),
      ).thenAnswer((_) async => Result.ok(testUser));
      when(
        () => mockAuthRepository.signOut(),
      ).thenAnswer((_) async => const Result.ok(null));

      await container.read(authViewModelProvider.future);
      final result = await container
          .read(authViewModelProvider.notifier)
          .signOut();

      expect(result, isA<Ok<void>>());
      expect(
        container.read(authViewModelProvider),
        const AsyncData<User?>(null),
      );
      verify(
        () => mockPushNotificationRepository.clearPushToken('user-1'),
      ).called(1);
    });

    test('deleteAccountWithPassword 성공 시 토큰을 해제하고 상태를 null로 전이한다', () async {
      when(() => mockAuthRepository.currentUid).thenReturn('user-1');
      when(
        () => mockUserRepository.getCurrentUserProfile(),
      ).thenAnswer((_) async => Result.ok(testUser));
      when(
        () => mockAuthRepository.deleteAccountWithPassword(
          currentPassword: 'password123',
          username: 'runner01',
        ),
      ).thenAnswer((_) async => const Result.ok(null));

      await container.read(authViewModelProvider.future);
      final result = await container
          .read(authViewModelProvider.notifier)
          .deleteAccountWithPassword(
            currentPassword: 'password123',
            username: 'runner01',
          );

      expect(result, isA<Ok<void>>());
      expect(
        container.read(authViewModelProvider),
        const AsyncData<User?>(null),
      );
      verify(
        () => mockPushNotificationRepository.clearPushToken('user-1'),
      ).called(1);
    });

    test('authStateChanges 스트림에서 null이 발행되면 사용자 상태를 초기화한다', () async {
      when(() => mockAuthRepository.currentUid).thenReturn('user-1');
      when(
        () => mockUserRepository.getCurrentUserProfile(),
      ).thenAnswer((_) async => Result.ok(testUser));

      await container.read(authViewModelProvider.future);
      expect(container.read(authViewModelProvider).value, testUser);

      authStateController.add(null);
      await pumpEventQueue();

      expect(
        container.read(authViewModelProvider),
        const AsyncData<User?>(null),
      );
    });
  });
}
