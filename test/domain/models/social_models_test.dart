import 'package:flutter_test/flutter_test.dart';
import 'package:move_sketch/domain/models/enums/activity_type.dart';
import 'package:move_sketch/domain/models/enums/friendship_status.dart';
import 'package:move_sketch/domain/models/enums/notification_type.dart';
import 'package:move_sketch/domain/models/social/app_notification.dart';
import 'package:move_sketch/domain/models/social/friendship.dart';
import 'package:move_sketch/domain/models/social/sketch_post.dart';
import 'package:move_sketch/domain/models/social/user.dart';
import 'package:move_sketch/utils/exceptions.dart';

void main() {
  const userA = UserSummary(
    uid: 'user-a',
    username: 'runner_a',
    nickname: '러너A',
  );
  const userB = UserSummary(
    uid: 'user-b',
    username: 'runner_b',
    nickname: '러너B',
  );

  group('UserSummary', () {
    test('toMap / fromMap 왕복 직렬화와 동등성 비교가 일치한다', () {
      const summary = UserSummary(
        uid: 'u1',
        username: 'movesketch_runner',
        nickname: '스케처',
        imageUrl: 'https://example.com/avatar.png',
      );

      expect(UserSummary.fromMap(summary.toMap()), summary);
    });
  });

  group('Friendship', () {
    test('create() 이후 발신/수신 판별, 상대 UID 조회, 수락/거절 상태 전이가 동작한다', () {
      final pending = Friendship.create(
        id: 'user-a_user-b',
        requesterId: userA.uid,
        receiverId: userB.uid,
      );

      expect(pending.isPending, isTrue);
      expect(pending.isAccepted, isFalse);
      expect(pending.isSentBy(userA.uid), isTrue);
      expect(pending.isReceivedBy(userB.uid), isTrue);
      expect(pending.getOtherUserId(userA.uid), userB.uid);
      expect(pending.getOtherUserId(userB.uid), userA.uid);
      expect(
        () => pending.getOtherUserId('stranger'),
        throwsA(isA<ValidationException>()),
      );

      final accepted = pending.accept();
      expect(accepted.isAccepted, isTrue);
      expect(pending.isPending, isTrue);

      final declined = pending.decline();
      expect(declined.status, FriendshipStatus.declined);
    });

    test('toMap / fromMap 왕복 직렬화가 favorites와 members를 보존한다', () {
      final now = DateTime(2026, 6, 1, 9, 0);
      final original = Friendship(
        id: 'user-a_user-b',
        requesterId: userA.uid,
        receiverId: userB.uid,
        status: FriendshipStatus.accepted,
        createdAt: now,
        updatedAt: now,
        members: const ['user-a', 'user-b'],
        favorites: const ['user-a'],
      );

      final restored = Friendship.fromMap(original.toMap());
      expect(restored.id, original.id);
      expect(restored.status, FriendshipStatus.accepted);
      expect(restored.isFavoriteOf('user-a'), isTrue);
      expect(restored.isFavoriteOf('user-b'), isFalse);
    });
  });

  group('SketchPost', () {
    test('toggleCheer()는 원본을 변경하지 않고 응원 집합과 개수를 반전시킨다', () {
      final post = SketchPost(
        id: 'post-1',
        authorId: userA.uid,
        author: userA,
        sketchUrl: 'https://example.com/sketch.png',
        locationTags: const ['마포구', '서대문구', '용산구'],
        locationIndex: 1,
        activityType: ActivityType.jogging,
        createdAt: DateTime(2026, 6, 1, 10, 0),
      );

      expect(post.locationTag, '서대문구');
      expect(post.isCheeredBy(userB.uid), isFalse);

      final cheered = post.toggleCheer(userB.uid);
      expect(post.cheerCount, 0);
      expect(cheered.cheerCount, 1);
      expect(cheered.isCheeredBy(userB.uid), isTrue);

      final uncheered = cheered.toggleCheer(userB.uid);
      expect(uncheered.cheerCount, 0);
      expect(uncheered.isCheeredBy(userB.uid), isFalse);
    });

    test('toMap / fromMap 왕복 직렬화가 응원 목록과 위치 태그를 보존한다', () {
      final original = SketchPost(
        id: 'post-1',
        authorId: userA.uid,
        author: userA,
        sketchUrl: 'https://example.com/sketch.png',
        caption: '오늘의 조깅!',
        locationTags: const ['마포구', '용산구', '성동구'],
        locationIndex: 2,
        activityType: ActivityType.jogging,
        cheeredUserIds: const {'user-b'},
        commentCount: 3,
        useSignature: true,
        routePolyline: 'abcd',
        createdAt: DateTime(2026, 6, 1, 10, 0),
      );

      final restored = SketchPost.fromMap(original.toMap());
      expect(restored.id, original.id);
      expect(restored.caption, '오늘의 조깅!');
      expect(restored.locationTag, '성동구');
      expect(restored.cheeredUserIds, {'user-b'});
      expect(restored.commentCount, 3);
      expect(restored.useSignature, isTrue);
      expect(restored.isDeleted, isFalse);
    });
  });

  group('AppNotification', () {
    test('markAsRead()와 message 포맷 및 toMap / fromMap 직렬화가 정상 동작한다', () {
      final notification = AppNotification.create(
        recipientId: userA.uid,
        sender: userB,
        type: NotificationType.cheer,
        targetSketchId: 'post-1',
      );

      expect(notification.isRead, isFalse);
      expect(notification.senderUid, userB.uid);
      expect(notification.message, contains(userB.nickname));

      final readNotification = notification.markAsRead();
      expect(notification.isRead, isFalse);
      expect(readNotification.isRead, isTrue);

      final restored = AppNotification.fromMap(readNotification.toMap());
      expect(restored.id, readNotification.id);
      expect(restored.type, NotificationType.cheer);
      expect(restored.isRead, isTrue);
      expect(restored.targetSketchId, 'post-1');
    });
  });
}
