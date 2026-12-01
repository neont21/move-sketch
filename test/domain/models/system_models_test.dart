import 'package:flutter_test/flutter_test.dart';
import 'package:move_sketch/domain/models/enums/update_type.dart';
import 'package:move_sketch/domain/models/system/app_version_policy.dart';

void main() {
  group('AppVersionPolicy', () {
    const policy = AppVersionPolicy(
      latestVersion: '1.3.0',
      latestBuildNumber: 20,
      minRequiredVersion: '1.1.0',
      minRequiredBuildNumber: 10,
      title: '업데이트 안내',
      releaseNotes: '안정화 패치',
      androidStoreUrl: 'https://play.google.com/store/apps/details?id=app',
      iosStoreUrl: 'https://apps.apple.com/app/id123',
    );

    test('빌드 번호에 따라 force / recommend / none 업데이트 유형을 판정한다', () {
      expect(policy.checkUpdateType(9), UpdateType.force);
      expect(policy.checkUpdateType(10), UpdateType.recommend);
      expect(policy.checkUpdateType(19), UpdateType.recommend);
      expect(policy.checkUpdateType(20), UpdateType.none);
      expect(policy.checkUpdateType(25), UpdateType.none);
    });

    test('toMap / fromMap 왕복 직렬화와 copyWith 불변성이 정상 동작한다', () {
      final restored = AppVersionPolicy.fromMap(policy.toMap());
      expect(restored, policy);

      final updated = policy.copyWith(latestBuildNumber: 21);
      expect(policy.latestBuildNumber, 20);
      expect(updated.latestBuildNumber, 21);
    });
  });
}
