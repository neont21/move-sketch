import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../utils/date_time_utils.dart';
import '../enums/character_type.dart';
import 'notification_settings.dart';

/// 피드, 댓글, 친구 목록 등 다른 도메인 객체에 내장되는 경량 사용자 요약 정보를 나타내는 불변 모델입니다.
@immutable
final class UserSummary {
  /// 사용자 고유 식별자.
  final String uid;

  /// 검색 및 멘션에 사용되는 고유 계정 아이디.
  final String username;

  /// 화면에 표시되는 사용자 닉네임.
  final String nickname;

  /// 사용자 프로필 이미지 URL.
  final String? imageUrl;

  const UserSummary({
    required this.uid,
    required this.username,
    required this.nickname,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'username': username,
      'nickname': nickname,
      'imageUrl': imageUrl,
    };
  }

  factory UserSummary.fromMap(Map<String, dynamic> map) {
    return UserSummary(
      uid: map['uid'] as String,
      username: map['username'] as String,
      nickname: map['nickname'] as String,
      imageUrl: map['imageUrl'] as String?,
    );
  }

  UserSummary copyWith({
    String? uid,
    String? username,
    String? nickname,
    ValueGetter<String?>? imageUrl,
  }) {
    return UserSummary(
      uid: uid ?? this.uid,
      username: username ?? this.username,
      nickname: nickname ?? this.nickname,
      imageUrl: imageUrl != null ? imageUrl() : this.imageUrl,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserSummary &&
          runtimeType == other.runtimeType &&
          uid == other.uid &&
          username == other.username &&
          nickname == other.nickname &&
          imageUrl == other.imageUrl;

  @override
  int get hashCode => Object.hash(uid, username, nickname, imageUrl);
}

/// 서비스에 가입된 사용자의 전체 프로필, 캐릭터, 알림 설정 및 계정 메타데이터를 나타내는 불변 모델입니다.
@immutable
final class User {
  /// 사용자 고유 식별자.
  final String uid;

  /// 중복 불가 고유 계정 아이디.
  final String username;

  /// 사용자 계정 이메일 주소.
  final String? email;

  /// 화면에 표시되는 사용자 닉네임.
  final String nickname;

  /// 프로필 이미지 URL.
  final String? imageUrl;

  /// 프로필 자기소개 문구.
  final String? description;

  /// 사용자가 선택한 대표 파트너 캐릭터 종류.
  final CharacterType selectedCharacter;

  /// 푸시 알림 및 운동 리마인더 설정 정보.
  final NotificationSettings notificationSettings;

  /// 원격 푸시 알림 수신을 위한 FCM 디바이스 토큰.
  final String? fcmToken;

  /// 계정 최초 가입 일시.
  final DateTime createdAt;

  /// 프로필 정보 최종 수정 일시.
  final DateTime? updatedAt;

  /// 회원 탈퇴 처리 일시.
  final DateTime? deletedAt;

  const User({
    required this.uid,
    required this.username,
    required this.email,
    required this.nickname,
    required this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.imageUrl,
    this.description,
    this.selectedCharacter = CharacterType.bear,
    this.notificationSettings = const NotificationSettings(),
    this.fcmToken,
  });

  /// 탈퇴 처리된 비활성 계정인지 여부.
  bool get isDeleted => deletedAt != null;

  /// 현재 사용자 정보로부터 경량 임베딩용 [UserSummary] 모델을 생성하여 반환합니다.
  UserSummary toSummary() {
    return UserSummary(
      uid: uid,
      username: username,
      nickname: nickname,
      imageUrl: imageUrl,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'username': username,
      'email': email,
      'nickname': nickname,
      'imageUrl': imageUrl,
      'description': description,
      'selectedCharacterId': selectedCharacter.id,
      'notificationSettings': notificationSettings.toMap(),
      'fcmToken': fcmToken,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'deletedAt': deletedAt != null ? Timestamp.fromDate(deletedAt!) : null,
    };
  }

  factory User.fromMap(Map<String, dynamic> map, {String? uid}) {
    return User(
      uid: (map['uid'] as String?) ?? uid ?? '',
      username: map['username'] as String? ?? '',
      email: map['email'] as String? ?? '',
      nickname: map['nickname'] as String,
      imageUrl: map['imageUrl'] as String?,
      description: map['description'] as String?,
      selectedCharacter: CharacterType.fromString(
        map['selectedCharacterId'] as String?,
      ),
      notificationSettings: map['notificationSettings'] != null
          ? NotificationSettings.fromMap(
              map['notificationSettings'] as Map<String, dynamic>,
            )
          : const NotificationSettings(),
      fcmToken: map['fcmToken'] as String?,
      createdAt: parseDateTime(map['createdAt']).toLocal(),
      updatedAt: tryParseDateTime(map['updatedAt'])?.toLocal(),
      deletedAt: tryParseDateTime(map['deletedAt'])?.toLocal(),
    );
  }

  User copyWith({
    String? uid,
    String? username,
    ValueGetter<String?>? email,
    String? nickname,
    ValueGetter<String?>? imageUrl,
    ValueGetter<String?>? description,
    CharacterType? selectedCharacter,
    NotificationSettings? notificationSettings,
    String? fcmToken,
    DateTime? createdAt,
    ValueGetter<DateTime?>? updatedAt,
    ValueGetter<DateTime?>? deletedAt,
  }) {
    return User(
      uid: uid ?? this.uid,
      username: username ?? this.username,
      email: email != null ? email() : this.email,
      nickname: nickname ?? this.nickname,
      imageUrl: imageUrl != null ? imageUrl() : this.imageUrl,
      description: description != null ? description() : this.description,
      selectedCharacter: selectedCharacter ?? this.selectedCharacter,
      notificationSettings: notificationSettings ?? this.notificationSettings,
      fcmToken: fcmToken ?? this.fcmToken,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt != null ? updatedAt() : this.updatedAt,
      deletedAt: deletedAt != null ? deletedAt() : this.deletedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User &&
          runtimeType == other.runtimeType &&
          uid == other.uid &&
          username == other.username &&
          email == other.email &&
          nickname == other.nickname &&
          imageUrl == other.imageUrl &&
          description == other.description &&
          selectedCharacter == other.selectedCharacter &&
          notificationSettings == other.notificationSettings &&
          fcmToken == other.fcmToken &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt &&
          deletedAt == other.deletedAt;

  @override
  int get hashCode => Object.hash(
    uid,
    username,
    email,
    nickname,
    imageUrl,
    description,
    selectedCharacter,
    notificationSettings,
    fcmToken,
    createdAt,
    updatedAt,
    deletedAt,
  );
}
