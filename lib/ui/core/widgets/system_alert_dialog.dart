import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'dialog_action_buttons.dart';

/// 제목, 본문 설명 및 취소·확인 버튼으로 구성된 공용 시스템 확인 다이얼로그 본문 위젯입니다.
class SystemAlertDialog extends StatelessWidget {
  /// 다이얼로그 상단 제목 문구.
  final String title;

  /// 다이얼로그 본문 안내 문구.
  final String description;

  /// 확인 버튼에 표시할 문구.
  final String confirmText;

  /// 확인 버튼을 눌렀을 때 실행할 콜백.
  final VoidCallback onConfirm;

  const SystemAlertDialog({
    super.key,
    required this.title,
    required this.description,
    required this.confirmText,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        spacing: 20,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.headlineSmall),
          Text(description, style: textTheme.labelMedium),
          DialogActionButtons(
            confirmText: confirmText,
            onConfirm: onConfirm,
            onCancel: () {
              context.pop();
            },
          ),
        ],
      ),
    );
  }
}
