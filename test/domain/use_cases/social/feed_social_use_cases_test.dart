import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:move_sketch/data/repositories/auth/auth_repository.dart';
import 'package:move_sketch/data/repositories/notification/notification_repository.dart';
import 'package:move_sketch/data/repositories/session_result/session_result_repository.dart';
import 'package:move_sketch/data/repositories/sketch_post/sketch_post_repository.dart';
import 'package:move_sketch/data/repositories/user/user_repository.dart';
import 'package:move_sketch/domain/models/enums/notification_type.dart';
import 'package:move_sketch/domain/models/social/app_notification.dart';
import 'package:move_sketch/domain/models/social/comment.dart';
import 'package:move_sketch/domain/models/social/user.dart';
import 'package:move_sketch/domain/use_cases/social/add_comment_use_case.dart';
import 'package:move_sketch/domain/use_cases/social/delete_sketch_post_use_case.dart';
import 'package:move_sketch/domain/use_cases/social/toggle_cheer_use_case.dart';
import 'package:move_sketch/utils/exceptions.dart';
import 'package:move_sketch/utils/result.dart';

class _MockSketchPostRepository extends Mock implements SketchPostRepository {}

class _MockSessionResultRepository extends Mock
    implements SessionResultRepository {}

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockUserRepository extends Mock implements UserRepository {}

class _MockNotificationRepository extends Mock
    implements NotificationRepository {}

void main() {
  late _MockSketchPostRepository sketchPostRepository;
  late _MockSessionResultRepository sessionResultRepository;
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

  setUpAll(() {
    registerFallbackValue(
      Comment(
        id: 'c1',
        sketchId: 'sketch-1',
        author: const UserSummary(uid: 'me', username: 'my_id', nickname: '나'),
        text: '댓글',
        createdAt: DateTime(2026, 6, 1),
      ),
    );
    registerFallbackValue(
      AppNotification(
        id: 'n1',
        recipientId: 'author',
        sender: const UserSummary(uid: 'me', username: 'my_id', nickname: '나'),
        type: NotificationType.cheer,
        createdAt: DateTime(2026, 6, 1),
      ),
    );
  });

  setUp(() {
    sketchPostRepository = _MockSketchPostRepository();
    sessionResultRepository = _MockSessionResultRepository();
    authRepository = _MockAuthRepository();
    userRepository = _MockUserRepository();
    notificationRepository = _MockNotificationRepository();
  });

  group('DeleteSketchPostUseCase', () {
    test('게시물 삭제 성공 시 연계된 세션 결과의 isShared를 false로 갱신한다', () async {
      when(
        () => sketchPostRepository.deletePost('sketch-1'),
      ).thenAnswer((_) async => const Result.ok(null));
      when(
        () => sessionResultRepository.updateShareStatus(
          sessionId: 'sketch-1',
          isShared: false,
        ),
      ).thenAnswer((_) async => const Result.ok(null));

      final useCase = DeleteSketchPostUseCase(
        sketchPostRepository: sketchPostRepository,
        sessionResultRepository: sessionResultRepository,
      );

      final result = await useCase.execute('sketch-1');

      expect(result, isA<Ok<void>>());
      verify(
        () => sessionResultRepository.updateShareStatus(
          sessionId: 'sketch-1',
          isShared: false,
        ),
      ).called(1);
    });

    test('게시물 삭제 실패 시 세션 결과 공유 상태를 변경하지 않는다', () async {
      when(
        () => sketchPostRepository.deletePost('sketch-1'),
      ).thenAnswer((_) async => const Result.error(DatabaseException('삭제 실패')));

      final useCase = DeleteSketchPostUseCase(
        sketchPostRepository: sketchPostRepository,
        sessionResultRepository: sessionResultRepository,
      );

      final result = await useCase.execute('sketch-1');

      expect(result, isA<Error<void>>());
      verifyZeroInteractions(sessionResultRepository);
    });
  });

  group('ToggleCheerUseCase', () {
    test('타인 게시물에 응원을 활성화할 때만 응원 알림을 발송한다', () async {
      when(() => authRepository.currentUid).thenReturn('me');
      when(
        () => sketchPostRepository.toggleCheer(
          sketchId: 'sketch-1',
          userId: 'me',
          isCheered: true,
        ),
      ).thenAnswer((_) async => const Result.ok(null));
      when(
        () => userRepository.getCurrentUserProfile(),
      ).thenAnswer((_) async => Result.ok(currentUser));
      when(
        () => notificationRepository.sendNotification(any()),
      ).thenAnswer((_) async => const Result.ok(null));

      final useCase = ToggleCheerUseCase(
        sketchPostRepository: sketchPostRepository,
        authRepository: authRepository,
        userRepository: userRepository,
        notificationRepository: notificationRepository,
      );

      final result = await useCase.execute(
        sketchId: 'sketch-1',
        sketchAuthorId: 'friend',
        isCurrentlyCheered: false,
      );
      await Future<void>.delayed(Duration.zero);

      expect(result, isA<Ok<void>>());
      final captured =
          verify(
                () => notificationRepository.sendNotification(captureAny()),
              ).captured.single
              as AppNotification;
      expect(captured.recipientId, 'friend');
      expect(captured.type, NotificationType.cheer);
    });

    test('본인 게시물 응원이거나 응원 취소 시에는 알림을 발송하지 않는다', () async {
      when(() => authRepository.currentUid).thenReturn('me');
      when(
        () => sketchPostRepository.toggleCheer(
          sketchId: any(named: 'sketchId'),
          userId: 'me',
          isCheered: any(named: 'isCheered'),
        ),
      ).thenAnswer((_) async => const Result.ok(null));

      final useCase = ToggleCheerUseCase(
        sketchPostRepository: sketchPostRepository,
        authRepository: authRepository,
        userRepository: userRepository,
        notificationRepository: notificationRepository,
      );

      await useCase.execute(
        sketchId: 'sketch-1',
        sketchAuthorId: 'me',
        isCurrentlyCheered: false,
      );
      await useCase.execute(
        sketchId: 'sketch-1',
        sketchAuthorId: 'friend',
        isCurrentlyCheered: true,
      );
      await Future<void>.delayed(Duration.zero);

      verifyZeroInteractions(notificationRepository);
    });
  });

  group('AddCommentUseCase', () {
    test('공백 댓글은 ValidationException을 반환한다', () async {
      when(() => authRepository.currentUid).thenReturn('me');
      final useCase = AddCommentUseCase(
        sketchPostRepository: sketchPostRepository,
        authRepository: authRepository,
        userRepository: userRepository,
        notificationRepository: notificationRepository,
      );

      final result = await useCase.execute(
        sketchId: 'sketch-1',
        sketchAuthorId: 'friend',
        text: '   ',
      );

      switch (result) {
        case Ok():
          fail('Error 분기여야 합니다.');
        case Error(:final error):
          expect(error, isA<ValidationException>());
      }
      verifyZeroInteractions(sketchPostRepository);
    });

    test('제3자가 답글 작성 시 원댓글 작성자와 게시물 작성자가 같으면 답글 알림 1건만 중복 없이 발송한다', () async {
      final savedReply = Comment(
        id: 'reply-1',
        sketchId: 'sketch-1',
        author: currentUser.toSummary(),
        text: '좋은 기록이네요!',
        parentCommentId: 'comment-1',
        createdAt: now,
      );
      when(() => authRepository.currentUid).thenReturn('me');
      when(
        () => userRepository.getCurrentUserProfile(),
      ).thenAnswer((_) async => Result.ok(currentUser));
      when(
        () => sketchPostRepository.addComment(
          sketchId: 'sketch-1',
          comment: any(named: 'comment'),
        ),
      ).thenAnswer((_) async => Result.ok(savedReply));
      when(
        () => notificationRepository.sendNotification(any()),
      ).thenAnswer((_) async => const Result.ok(null));

      final useCase = AddCommentUseCase(
        sketchPostRepository: sketchPostRepository,
        authRepository: authRepository,
        userRepository: userRepository,
        notificationRepository: notificationRepository,
      );

      final result = await useCase.execute(
        sketchId: 'sketch-1',
        sketchAuthorId: 'author',
        text: '좋은 기록이네요!',
        parentCommentId: 'comment-1',
        parentCommentAuthorId: 'author',
      );
      await Future<void>.delayed(Duration.zero);

      expect(result, isA<Ok<Comment>>());
      final captured = verify(
        () => notificationRepository.sendNotification(captureAny()),
      ).captured;
      expect(captured.length, 1);
      expect((captured.single as AppNotification).type, NotificationType.reply);
    });

    test(
      '제3자가 다른 사람의 댓글에 답글 작성 시 원댓글 작성자(reply)와 게시물 작성자(comment) 모두에게 알림을 발송한다',
      () async {
        final savedReply = Comment(
          id: 'reply-2',
          sketchId: 'sketch-1',
          author: currentUser.toSummary(),
          text: '저도 동감해요!',
          parentCommentId: 'comment-1',
          createdAt: now,
        );
        when(() => authRepository.currentUid).thenReturn('me');
        when(
          () => userRepository.getCurrentUserProfile(),
        ).thenAnswer((_) async => Result.ok(currentUser));
        when(
          () => sketchPostRepository.addComment(
            sketchId: 'sketch-1',
            comment: any(named: 'comment'),
          ),
        ).thenAnswer((_) async => Result.ok(savedReply));
        when(
          () => notificationRepository.sendNotification(any()),
        ).thenAnswer((_) async => const Result.ok(null));

        final useCase = AddCommentUseCase(
          sketchPostRepository: sketchPostRepository,
          authRepository: authRepository,
          userRepository: userRepository,
          notificationRepository: notificationRepository,
        );

        final result = await useCase.execute(
          sketchId: 'sketch-1',
          sketchAuthorId: 'post-author',
          text: '저도 동감해요!',
          parentCommentId: 'comment-1',
          parentCommentAuthorId: 'comment-author',
        );
        await Future<void>.delayed(Duration.zero);

        expect(result, isA<Ok<Comment>>());
        final notifications = verify(
          () => notificationRepository.sendNotification(captureAny()),
        ).captured.cast<AppNotification>();

        expect(notifications.length, 2);
        expect(notifications[0].recipientId, 'comment-author');
        expect(notifications[0].type, NotificationType.reply);
        expect(notifications[1].recipientId, 'post-author');
        expect(notifications[1].type, NotificationType.comment);
      },
    );
  });
}
