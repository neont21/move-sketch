import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:move_sketch/data/repositories/auth/auth_repository.dart';
import 'package:move_sketch/data/repositories/friendship/friendship_repository.dart';
import 'package:move_sketch/data/repositories/notification/notification_repository.dart';
import 'package:move_sketch/data/repositories/user/user_repository.dart';
import 'package:move_sketch/domain/models/enums/friendship_status.dart';
import 'package:move_sketch/domain/models/enums/notification_type.dart';
import 'package:move_sketch/domain/models/social/app_notification.dart';
import 'package:move_sketch/domain/models/social/friendship.dart';
import 'package:move_sketch/domain/models/social/user.dart';
import 'package:move_sketch/domain/use_cases/social/accept_friend_request_use_case.dart';
import 'package:move_sketch/domain/use_cases/social/block_user_use_case.dart';
import 'package:move_sketch/domain/use_cases/social/cancel_friend_request_use_case.dart';
import 'package:move_sketch/domain/use_cases/social/decline_friend_request_use_case.dart';
import 'package:move_sketch/domain/use_cases/social/remove_friend_use_case.dart';
import 'package:move_sketch/domain/use_cases/social/send_friend_request_use_case.dart';
import 'package:move_sketch/domain/use_cases/social/unblock_user_use_case.dart';
import 'package:move_sketch/utils/exceptions.dart';
import 'package:move_sketch/utils/result.dart';

class _MockFriendshipRepository extends Mock implements FriendshipRepository {}

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockUserRepository extends Mock implements UserRepository {}

class _MockNotificationRepository extends Mock
    implements NotificationRepository {}

void main() {
  late _MockFriendshipRepository friendshipRepository;
  late _MockAuthRepository authRepository;
  late _MockUserRepository userRepository;
  late _MockNotificationRepository notificationRepository;

  final now = DateTime(2026, 6, 1, 10, 0);
  final currentUser = User(
    uid: 'me',
    username: 'my_id',
    email: 'me@example.com',
    nickname: '나',
    createdAt: now,
  );
  const targetUser = UserSummary(
    uid: 'target',
    username: 'target_id',
    nickname: '상대방',
  );

  setUpAll(() {
    registerFallbackValue(
      AppNotification(
        id: 'n1',
        recipientId: 'target',
        sender: const UserSummary(uid: 'me', username: 'my_id', nickname: '나'),
        type: NotificationType.requestFriend,
        createdAt: DateTime(2026, 6, 1),
      ),
    );
    registerFallbackValue(targetUser);
  });

  setUp(() {
    friendshipRepository = _MockFriendshipRepository();
    authRepository = _MockAuthRepository();
    userRepository = _MockUserRepository();
    notificationRepository = _MockNotificationRepository();
  });

  group('SendFriendRequestUseCase & AcceptFriendRequestUseCase', () {
    test('미인증 상태에서는 AuthException을 반환하고 저장소를 호출하지 않는다', () async {
      when(() => authRepository.currentUid).thenReturn(null);
      final sendUseCase = SendFriendRequestUseCase(
        friendshipRepository: friendshipRepository,
        authRepository: authRepository,
        userRepository: userRepository,
        notificationRepository: notificationRepository,
      );

      final result = await sendUseCase.execute('target');

      switch (result) {
        case Ok():
          fail('Error 분기여야 합니다.');
        case Error(:final error):
          expect(error, isA<AuthException>());
      }
      verifyZeroInteractions(friendshipRepository);
    });

    test('SendFriendRequestUseCase 성공 시 requestFriend 알림을 비동기로 발송한다', () async {
      final friendship = Friendship.create(
        id: 'me_target',
        requesterId: 'me',
        receiverId: 'target',
      );
      when(() => authRepository.currentUid).thenReturn('me');
      when(
        () => friendshipRepository.sendFriendRequest(
          currentUserId: 'me',
          targetUserId: 'target',
        ),
      ).thenAnswer((_) async => Result.ok(friendship));
      when(
        () => userRepository.getCurrentUserProfile(),
      ).thenAnswer((_) async => Result.ok(currentUser));
      when(
        () => notificationRepository.sendNotification(any()),
      ).thenAnswer((_) async => const Result.ok(null));

      final useCase = SendFriendRequestUseCase(
        friendshipRepository: friendshipRepository,
        authRepository: authRepository,
        userRepository: userRepository,
        notificationRepository: notificationRepository,
      );

      final result = await useCase.execute('target');
      await Future<void>.delayed(Duration.zero);

      expect(result, isA<Ok<Friendship>>());
      final captured =
          verify(
                () => notificationRepository.sendNotification(captureAny()),
              ).captured.single
              as AppNotification;
      expect(captured.recipientId, 'target');
      expect(captured.type, NotificationType.requestFriend);
    });

    test(
      'AcceptFriendRequestUseCase 성공 시 acceptFriend 알림을 비동기로 발송한다',
      () async {
        final accepted = Friendship.create(
          id: 'me_target',
          requesterId: 'target',
          receiverId: 'me',
          status: FriendshipStatus.accepted,
        );
        when(() => authRepository.currentUid).thenReturn('me');
        when(
          () => friendshipRepository.acceptFriendRequest(
            currentUserId: 'me',
            targetUserId: 'target',
          ),
        ).thenAnswer((_) async => Result.ok(accepted));
        when(
          () => userRepository.getCurrentUserProfile(),
        ).thenAnswer((_) async => Result.ok(currentUser));
        when(
          () => notificationRepository.sendNotification(any()),
        ).thenAnswer((_) async => const Result.ok(null));

        final useCase = AcceptFriendRequestUseCase(
          friendshipRepository: friendshipRepository,
          authRepository: authRepository,
          userRepository: userRepository,
          notificationRepository: notificationRepository,
        );

        final result = await useCase.execute('target');
        await Future<void>.delayed(Duration.zero);

        expect(result, isA<Ok<Friendship>>());
        final captured =
            verify(
                  () => notificationRepository.sendNotification(captureAny()),
                ).captured.single
                as AppNotification;
        expect(captured.recipientId, 'target');
        expect(captured.type, NotificationType.acceptFriend);
      },
    );
  });

  group('거절·취소·삭제·차단·해제 UseCase', () {
    test('인증된 사용자의 UID로 각 FriendshipRepository 메서드를 정확히 위임한다', () async {
      when(() => authRepository.currentUid).thenReturn('me');
      when(
        () => friendshipRepository.declineFriendRequest(
          currentUserId: 'me',
          targetUserId: 'target',
        ),
      ).thenAnswer((_) async => const Result.ok(null));
      when(
        () => friendshipRepository.cancelFriendRequest(
          currentUserId: 'me',
          targetUserId: 'target',
        ),
      ).thenAnswer((_) async => const Result.ok(null));
      when(
        () => friendshipRepository.removeFriend(
          currentUserId: 'me',
          targetUserId: 'target',
        ),
      ).thenAnswer((_) async => const Result.ok(null));
      when(
        () => friendshipRepository.blockUser(
          currentUserId: 'me',
          targetUser: targetUser,
        ),
      ).thenAnswer((_) async => const Result.ok(null));
      when(
        () => friendshipRepository.unblockUser(
          currentUserId: 'me',
          targetUserId: 'target',
        ),
      ).thenAnswer((_) async => const Result.ok(null));

      expect(
        await DeclineFriendRequestUseCase(
          friendshipRepository: friendshipRepository,
          authRepository: authRepository,
        ).execute('target'),
        isA<Ok<void>>(),
      );
      expect(
        await CancelFriendRequestUseCase(
          friendshipRepository: friendshipRepository,
          authRepository: authRepository,
        ).execute('target'),
        isA<Ok<void>>(),
      );
      expect(
        await RemoveFriendUseCase(
          friendshipRepository: friendshipRepository,
          authRepository: authRepository,
        ).execute('target'),
        isA<Ok<void>>(),
      );
      expect(
        await BlockUserUseCase(
          friendshipRepository: friendshipRepository,
          authRepository: authRepository,
        ).execute(targetUser),
        isA<Ok<void>>(),
      );
      expect(
        await UnblockUserUseCase(
          friendshipRepository: friendshipRepository,
          authRepository: authRepository,
        ).execute('target'),
        isA<Ok<void>>(),
      );

      verify(
        () => friendshipRepository.declineFriendRequest(
          currentUserId: 'me',
          targetUserId: 'target',
        ),
      ).called(1);
      verify(
        () => friendshipRepository.cancelFriendRequest(
          currentUserId: 'me',
          targetUserId: 'target',
        ),
      ).called(1);
      verify(
        () => friendshipRepository.removeFriend(
          currentUserId: 'me',
          targetUserId: 'target',
        ),
      ).called(1);
      verify(
        () => friendshipRepository.blockUser(
          currentUserId: 'me',
          targetUser: targetUser,
        ),
      ).called(1);
      verify(
        () => friendshipRepository.unblockUser(
          currentUserId: 'me',
          targetUserId: 'target',
        ),
      ).called(1);
    });
  });
}
