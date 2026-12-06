import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:move_sketch/config/dependencies.dart';
import 'package:move_sketch/data/repositories/auth/auth_repository.dart';
import 'package:move_sketch/data/repositories/notification/push_notification_repository.dart';
import 'package:move_sketch/data/repositories/session/session_repository.dart';
import 'package:move_sketch/data/repositories/session_result/session_result_repository.dart';
import 'package:move_sketch/data/repositories/sketch_post/sketch_post_repository.dart';
import 'package:move_sketch/data/repositories/user/user_repository.dart';
import 'package:move_sketch/domain/models/enums/activity_type.dart';
import 'package:move_sketch/domain/models/social/sketch_post.dart';
import 'package:move_sketch/domain/models/social/user.dart';
import 'package:move_sketch/ui/feed/view_models/feed_viewmodel.dart';
import 'package:move_sketch/utils/exceptions.dart';
import 'package:move_sketch/utils/result.dart';

import '../../../helpers/firebase_test_helper.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockUserRepository extends Mock implements UserRepository {}

class MockPushNotificationRepository extends Mock
    implements PushNotificationRepository {}

class MockSessionRepository extends Mock implements SessionRepository {}

class MockSketchPostRepository extends Mock implements SketchPostRepository {}

class MockSessionResultRepository extends Mock
    implements SessionResultRepository {}

void main() {
  late MockAuthRepository mockAuthRepository;
  late MockUserRepository mockUserRepository;
  late MockPushNotificationRepository mockPushNotificationRepository;
  late MockSessionRepository mockSessionRepository;
  late MockSketchPostRepository mockSketchPostRepository;
  late MockSessionResultRepository mockSessionResultRepository;
  late ProviderContainer container;

  final baseTime = DateTime.utc(2026, 4, 1, 9, 0, 0);
  final testUser = User(
    uid: 'user-1',
    username: 'runner01',
    email: 'runner01@example.com',
    nickname: '러너',
    createdAt: baseTime,
  );

  SketchPost buildPost(int index) {
    return SketchPost(
      id: 'post-$index',
      authorId: 'user-1',
      author: const UserSummary(
        uid: 'user-1',
        username: 'runner01',
        nickname: '러너',
      ),
      sketchUrl: 'https://example.com/$index.png',
      locationTags: const ['강남구'],
      locationIndex: 0,
      activityType: ActivityType.jogging,
      createdAt: baseTime.subtract(Duration(minutes: index)),
    );
  }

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
        sketchPostRepositoryProvider.overrideWithValue(
          mockSketchPostRepository,
        ),
        sessionResultRepositoryProvider.overrideWithValue(
          mockSessionResultRepository,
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
    mockSketchPostRepository = MockSketchPostRepository();
    mockSessionResultRepository = MockSessionResultRepository();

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

  group('build (초기 피드 로드)', () {
    test('로그인된 사용자가 없으면 AuthException으로 AsyncError 상태가 된다', () async {
      when(() => mockAuthRepository.currentUid).thenReturn(null);

      final sub = container.listen(feedViewModelProvider, (_, _) {});
      await pumpEventQueue();

      final state = sub.read();
      expect(state, isA<AsyncError<FeedState>>());
      expect(state.error, isA<AuthException>());
      sub.close();
    });

    test('게시물 개수가 20개 미만이면 hasReachedMax가 true로 초기화된다', () async {
      when(
        () => mockSketchPostRepository.getFeedPosts(
          currentUserId: 'user-1',
          limit: 20,
        ),
      ).thenAnswer((_) async => Result.ok([buildPost(0), buildPost(1)]));

      final state = await container.read(feedViewModelProvider.future);

      expect(state.sketches, hasLength(2));
      expect(state.hasReachedMax, isTrue);
    });
  });

  group('fetchMore & refreshFeed', () {
    test(
      'fetchMore는 마지막 게시물 시각 커서로 추가 페이지를 이어 붙이고 hasReachedMax를 갱신한다',
      () async {
        final firstPage = List.generate(20, buildPost);
        final secondPage = [buildPost(20), buildPost(21)];

        when(
          () => mockSketchPostRepository.getFeedPosts(
            currentUserId: 'user-1',
            limit: 20,
          ),
        ).thenAnswer((_) async => Result.ok(firstPage));
        when(
          () => mockSketchPostRepository.getFeedPosts(
            currentUserId: 'user-1',
            limit: 20,
            lastCreatedAt: firstPage.last.createdAt,
          ),
        ).thenAnswer((_) async => Result.ok(secondPage));

        final initial = await container.read(feedViewModelProvider.future);
        expect(initial.hasReachedMax, isFalse);

        final result = await container
            .read(feedViewModelProvider.notifier)
            .fetchMore();
        expect(result, isA<Ok<void>>());

        final updated = container.read(feedViewModelProvider).value!;
        expect(updated.sketches, hasLength(22));
        expect(updated.isFetchingMore, isFalse);
        expect(updated.hasReachedMax, isTrue);

        await container.read(feedViewModelProvider.notifier).fetchMore();
        verify(
              () => mockSketchPostRepository.getFeedPosts(
            currentUserId: 'user-1',
            limit: 20,
            lastCreatedAt: firstPage.last.createdAt,
          ),
        ).called(1);
      },
    );

    test('fetchMore 실패 시 isFetchingMore를 false로 되돌리고 Error를 반환한다', () async {
      final firstPage = List.generate(20, buildPost);
      when(
        () => mockSketchPostRepository.getFeedPosts(
          currentUserId: 'user-1',
          limit: 20,
        ),
      ).thenAnswer((_) async => Result.ok(firstPage));
      when(
        () => mockSketchPostRepository.getFeedPosts(
          currentUserId: 'user-1',
          limit: 20,
          lastCreatedAt: firstPage.last.createdAt,
        ),
      ).thenAnswer(
        (_) async => const Result.error(NetworkException('네트워크 오류')),
      );

      await container.read(feedViewModelProvider.future);
      final result = await container
          .read(feedViewModelProvider.notifier)
          .fetchMore();

      expect(result, isA<Error<void>>());
      final state = container.read(feedViewModelProvider).value!;
      expect(state.isFetchingMore, isFalse);
      expect(state.sketches, hasLength(20));
    });

    test('refreshFeed 성공 시 최신 첫 페이지로 교체하고 실패 시 기존 목록을 유지한다', () async {
      when(
        () => mockSketchPostRepository.getFeedPosts(
          currentUserId: 'user-1',
          limit: 20,
        ),
      ).thenAnswer((_) async => Result.ok([buildPost(0), buildPost(1)]));

      await container.read(feedViewModelProvider.future);
      final notifier = container.read(feedViewModelProvider.notifier);

      when(
        () => mockSketchPostRepository.getFeedPosts(
          currentUserId: 'user-1',
          limit: 20,
        ),
      ).thenAnswer((_) async => Result.ok([buildPost(99)]));

      final okResult = await notifier.refreshFeed();
      expect(okResult, isA<Ok<void>>());
      expect(
        container.read(feedViewModelProvider).value?.sketches.first.id,
        'post-99',
      );

      when(
        () => mockSketchPostRepository.getFeedPosts(
          currentUserId: 'user-1',
          limit: 20,
        ),
      ).thenAnswer((_) async => const Result.error(DatabaseException('실패')));

      final errorResult = await notifier.refreshFeed();
      expect(errorResult, isA<Error<void>>());
      expect(
        container.read(feedViewModelProvider).value?.isRefreshing,
        isFalse,
      );
      expect(
        container.read(feedViewModelProvider).value?.sketches.first.id,
        'post-99',
      );
    });
  });

  group('deletePost', () {
    test('deletePost 성공 시 해당 게시물을 상태에서 제거하고 실패 시 유지한다', () async {
      when(
        () => mockSketchPostRepository.getFeedPosts(
          currentUserId: 'user-1',
          limit: 20,
        ),
      ).thenAnswer((_) async => Result.ok([buildPost(0), buildPost(1)]));
      when(
        () => mockSketchPostRepository.deletePost('post-0'),
      ).thenAnswer((_) async => const Result.ok(null));
      when(
        () => mockSessionResultRepository.updateShareStatus(
          sessionId: 'post-0',
          isShared: false,
        ),
      ).thenAnswer((_) async => const Result.ok(null));

      await container.read(feedViewModelProvider.future);
      final notifier = container.read(feedViewModelProvider.notifier);

      final okResult = await notifier.deletePost('post-0');
      expect(okResult, isA<Ok<void>>());
      expect(
        container
            .read(feedViewModelProvider)
            .value
            ?.sketches
            .map((post) => post.id)
            .toList(),
        ['post-1'],
      );

      when(
        () => mockSketchPostRepository.deletePost('post-1'),
      ).thenAnswer((_) async => const Result.error(DatabaseException('삭제 실패')));

      final errorResult = await notifier.deletePost('post-1');
      expect(errorResult, isA<Error<void>>());
      expect(
        container.read(feedViewModelProvider).value?.sketches,
        hasLength(1),
      );
    });
  });
}
