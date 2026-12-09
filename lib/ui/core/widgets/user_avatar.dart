import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../utils/image_provider_utils.dart';

/// 사용자 프로필 이미지, 탈퇴 기본 이미지 또는 아이디 해시 기반 기본 발바닥 아바타를 표시하는 원형 아바타 위젯입니다.
class UserAvatar extends StatelessWidget {
  /// 기본 아바타 색상 시드 생성과 탈퇴 계정 판별에 사용하는 사용자 아이디.
  final String username;

  /// 원격 프로필 이미지 URL.
  final String? imageUrl;

  /// 아바타 원의 반지름.
  final double radius;

  /// 아바타 탭 시 실행할 콜백. (탈퇴 계정은 탭 비활성화)
  final VoidCallback? onTap;

  /// 탈퇴 처리된 계정 여부.
  final bool isDeleted;

  const UserAvatar({
    super.key,
    required this.username,
    this.imageUrl,
    this.radius = 20,
    this.onTap,
    this.isDeleted = false,
  });

  bool get _isDeletedUser => isDeleted || username.startsWith('deleted_');

  // 사용자 아이디를 기반으로 일관된 그라데이션 시드를 생성하기 위한 FNV-1a 32비트 해시 함수입니다.
  static int _deterministicHash(String text) {
    var hash = 0x811c9dc5;
    for (var index = 0; index < text.length; index++) {
      hash ^= text.codeUnitAt(index);
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash;
  }

  @override
  Widget build(BuildContext context) {
    final diameter = radius * 2;

    Widget avatar;

    if (_isDeletedUser) {
      avatar = ClipOval(
        child: Image.asset(
          'assets/default_profile.png',
          width: diameter,
          height: diameter,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildPawAvatar(diameter),
        ),
      );
    } else if (imageUrl != null && imageUrl!.isNotEmpty) {
      avatar = ClipOval(
        child: Image(
          image: ImageProviderUtils.resolve(imageUrl!),
          width: diameter,
          height: diameter,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildPawAvatar(diameter),
        ),
      );
    } else {
      avatar = _buildPawAvatar(diameter);
    }

    if (onTap != null && !_isDeletedUser) {
      avatar = MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(onTap: onTap, child: avatar),
      );
    }

    return avatar;
  }

  // 프로필 이미지가 없거나 로드에 실패했을 때 아이디 해시 기반 파스텔 그라데이션 발바닥 아바타를 생성합니다.
  Widget _buildPawAvatar(double diameter) {
    final seed = _deterministicHash(username.isEmpty ? 'guest' : username);
    final random = Random(seed);

    final hue1 = random.nextDouble() * 360.0;
    final hue2 = (hue1 + 35.0 + random.nextDouble() * 45.0) % 360.0;
    final color1 = HSLColor.fromAHSL(1.0, hue1, 0.55, 0.82).toColor();
    final color2 = HSLColor.fromAHSL(1.0, hue2, 0.65, 0.72).toColor();

    final gradientAngle = random.nextDouble() * pi * 2;

    final rotation = (random.nextDouble() - 0.5) * 0.7;
    final scale = 0.90 + random.nextDouble() * 0.15;

    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment(cos(gradientAngle), sin(gradientAngle)),
          end: Alignment(-cos(gradientAngle), -sin(gradientAngle)),
          colors: [color1, color2],
        ),
      ),
      child: Center(
        child: Transform.rotate(
          angle: rotation,
          child: Transform.scale(
            scale: scale,
            child: Icon(
              Icons.pets,
              size: diameter * 0.52,
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
        ),
      ),
    );
  }
}
