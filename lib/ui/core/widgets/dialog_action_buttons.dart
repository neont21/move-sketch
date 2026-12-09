import 'package:material_ui/material_ui.dart';

/// 다이얼로그 하단에 취소 버튼과 확인 버튼을 균등 너비로 배치하는 공용 액션 버튼 위젯입니다.
class DialogActionButtons extends StatelessWidget {
  /// 취소 버튼에 표시할 문구.
  final String cancelText;

  /// 확인 버튼에 표시할 문구.
  final String confirmText;

  /// 취소 버튼을 눌렀을 때 실행할 콜백.
  final VoidCallback onCancel;

  /// 확인 버튼을 눌렀을 때 실행할 콜백.
  final VoidCallback onConfirm;

  /// 확인 버튼의 배경 색상.
  final Color? confirmColor;

  const DialogActionButtons({
    super.key,
    this.cancelText = '취소',
    required this.confirmText,
    required this.onCancel,
    required this.onConfirm,
    this.confirmColor,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Row(
      spacing: 20,
      children: [
        Expanded(
          child: SizedBox(
            height: 40,
            child: ElevatedButton(
              onPressed: onCancel,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.outline,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(
                cancelText,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.tertiaryContainer,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: SizedBox(
            height: 40,
            child: ElevatedButton(
              onPressed: onConfirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: confirmColor ?? colorScheme.primary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(
                confirmText,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onPrimary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
