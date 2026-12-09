import 'package:material_ui/material_ui.dart';

/// 라벨, 힌트, 비밀번호 표시 토글 및 유효성 검증을 지원하는 앱 표준 [TextFormField] 래퍼 위젯입니다.
class LabeledTextFormField extends StatelessWidget {
  /// 소프트 키보드 입력 유형.
  final TextInputType inputType;

  /// 입력 필드 상단 라벨 텍스트.
  final String? labelText;

  /// 입력 전 표시할 플레이스홀더 텍스트.
  final String hintText;

  /// 비밀번호 평문 노출 여부. (`null`이면 비밀번호 토글 아이콘 미표시)
  final bool? showPassword;

  /// 비밀번호 표시/숨김 아이콘 탭 콜백.
  final VoidCallback? toggleVisibility;

  /// 입력 가능한 최대 글자 수.
  final int? maxLength;

  /// 입력 필드 최대 줄 수.
  final int maxLines;

  /// 초기 입력값.
  final String? initialValue;

  /// 외부에서 입력 상태를 제어하는 컨트롤러.
  final TextEditingController? controller;

  /// 폼 검증 시 호출되는 유효성 검사 콜백.
  final FormFieldValidator<String>? validator;

  /// 입력값이 변경될 때 호출되는 콜백.
  final ValueChanged<String>? onChanged;

  /// 입력 필드 활성화 여부.
  final bool enabled;

  /// 자동 유효성 검증 동작 모드.
  final AutovalidateMode? autoValidateMode;

  /// 키보드 완료/다음 액션 버튼 유형.
  final TextInputAction? textInputAction;

  /// 키보드 액션 버튼을 눌렀을 때 호출되는 콜백.
  final ValueChanged<String>? onFieldSubmitted;

  const LabeledTextFormField({
    super.key,
    this.inputType = TextInputType.name,
    this.labelText,
    required this.hintText,
    this.showPassword,
    this.toggleVisibility,
    this.maxLength,
    this.maxLines = 1,
    this.initialValue,
    this.controller,
    this.validator,
    this.onChanged,
    this.enabled = true,
    this.autoValidateMode,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    ColorScheme colorScheme = Theme.of(context).colorScheme;

    return TextFormField(
      controller: controller,
      keyboardType: inputType,
      initialValue: initialValue,
      obscureText: !(showPassword ?? true),
      maxLines: maxLines,
      maxLength: maxLength,
      enabled: enabled,
      validator: validator,
      onChanged: onChanged,
      autovalidateMode: autoValidateMode,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        suffixIcon: (showPassword == null)
            ? null
            : IconButton(
                onPressed: toggleVisibility,
                icon: Icon(
                  showPassword! ? Icons.visibility : Icons.visibility_off,
                  color: colorScheme.tertiaryContainer,
                ),
              ),
      ),
    );
  }
}
