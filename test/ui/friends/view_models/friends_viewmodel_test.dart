import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:move_sketch/config/dependencies.dart';
import 'package:move_sketch/data/repositories/auth/auth_repository.dart';
import 'package:move_sketch/data/repositories/friendship/friendship_repository.dart';
import 'package:move_sketch/data/repositories/notification/push_notification_repository.dart';
import 'package:move_sketch/data/repositories/session/session_repository.dart';
import 'package:move_sketch/data/repositories/user/user_repository.dart';
import 'package:move_sketch/domain/models/social/user.dart';
import 'package:move_sketch/ui/friends/view_models/friends_viewmodel.dart';
import 'package:move_sketch/utils/exceptions.dart';
import 'package:move_sketch/utils/result.dart';

import '../../../helpers/firebase_test_helper.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockUserRepository extends Mock implements UserRepository {}

class MockPushNotificationRepository extends Mock
    implements PushNotificationRepository {}

class MockSessionRepository extends Mock implements SessionRepository {}

class MockFriendshipRepository extends Mock implements FriendshipRepository {}

void main() {
  late MockAuthRepository mockAuthRepository;
  late MockUserRepository mockUserRepository;
  late MockPushNotificationRepository mockPushNotificationRepository;
  late MockSessionRepository mockSessionRepository;
  late MockFriendshipRepository mockFriendshipRepository;
  late ProviderContainer container;

  final testUser = User(
    uid: 'user-1',
    username: 'runner01',
    email: 'runner01@example.com',
    nickname: '러너',
    createdAt: DateTime.utc(2026, 4, 1),
  );
  const friendSummary = UserSummary(
    uid: 'friend-1',
    username: 'friend01',
    nickname: '친구1',
  );
  const requestSummary = UserSummary(
    uid: 'requester-1',
    username: 'req01',
    nickname: '요청자1',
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
        friendshipRepositoryProvider.overrideWithValue(
          mockFriendshipRepository,
        ),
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
    mockFriendshipRepository = MockFriendshipRepository();

    when(
      () => mockAuthRepository.authStateChanges,
    ).thenAnswer((_) => const Stream.empty());
    when(() => mockAuthRepository.currentUid).thenReturn('user-1');
    when(
      () => mockUserRepository.getCurrentUserProfile(),
    ).thenAnswer((_) async => Result.ok(testUser));
    when(
      () => mockPushNotificationRepository.initializePushNotifications(any()),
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

  group('FriendsViewModel.build', () {
    test('로그인된 사용자가 없으면 AuthException으로 AsyncError 상태가 된다', () async {
      when(() => mockAuthRepository.currentUid).thenReturn(null);

      final sub = container.listen(friendsViewModelProvider, (_, _) {});
      await pumpEventQueue();

      final state = sub.read();
      expect(state, isA<AsyncError<FriendsState>>());
      expect(state.error, isA<AuthException>());
      sub.close();
    });

    test('친구 목록과 받은 요청 목록을 병렬 조회해 FriendsState를 반환한다', () async {
      when(
        () => mockFriendshipRepository.getFriends('user-1'),
      ).thenAnswer((_) async => const Result.ok([friendSummary]));
      when(
        () => mockFriendshipRepository.getReceivedFriendRequests('user-1'),
      ).thenAnswer((_) async => const Result.ok([requestSummary]));

      final sub = container.listen(friendsViewModelProvider, (_, _) {});
      final state = await container.read(friendsViewModelProvider.future);

      expect(state.friends, [friendSummary]);
      expect(state.receivedRequests, [requestSummary]);
      expect(state.isProcessing, isFalse);
      sub.close();
    });

    test('친구 목록 또는 요청 목록 조회가 실패하면 AsyncError 상태로 전이한다', () async {
      when(() => mockFriendshipRepository.getFriends('user-1')).thenAnswer(
        (_) async => const Result.error(NetworkException('친구 조회 실패')),
      );
      when(
        () => mockFriendshipRepository.getReceivedFriendRequests('user-1'),
      ).thenAnswer((_) async => const Result.ok([requestSummary]));

      final sub = container.listen(friendsViewModelProvider, (_, _) {});
      await pumpEventQueue();

      final state = sub.read();
      expect(state, isA<AsyncError<FriendsState>>());
      expect(state.error, isA<NetworkException>());
      sub.close();
    });
  });
}
