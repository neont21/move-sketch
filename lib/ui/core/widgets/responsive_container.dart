import 'package:material_ui/material_ui.dart';

/// 태블릿·웹 등 넓은 화면에서 콘텐츠 최대 너비를 제한하고 중앙 정렬하는 반응형 컨테이너 위젯입니다.
class ResponsiveContainer extends StatelessWidget {
  /// 일반 콘텐츠 화면의 기본 최대 너비.
  static const double defaultContentWidth = 840.0;

  /// 읽기 중심 텍스트 화면의 기본 최대 너비.
  static const double defaultTextWidth = 800.0;

  /// 미디어 포함 폼 화면의 기본 최대 너비.
  static const double defaultMediaFormWidth = 640.0;

  /// 일반 입력 폼 화면의 기본 최대 너비.
  static const double defaultFormWidth = 560.0;

  /// 내부에 배치할 자식 위젯.
  final Widget child;

  /// 콘텐츠 영역에 적용할 최대 가로 너비.
  final double maxWidth;

  /// 자식 위젯 주변에 적용할 내부 여백.
  final EdgeInsetsGeometry? padding;

  /// 컨테이너 전체 배경 색상.
  final Color? backgroundColor;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = defaultContentWidth,
    this.padding,
    this.backgroundColor,
  });

  /// 입력 폼 화면용 최대 너비([defaultFormWidth])를 적용하는 [ResponsiveContainer]를 생성합니다.
  const ResponsiveContainer.form({
    super.key,
    required this.child,
    this.padding,
    this.backgroundColor,
  }) : maxWidth = defaultFormWidth;

  /// 긴 텍스트 화면용 최대 너비([defaultTextWidth])를 적용하는 [ResponsiveContainer]를 생성합니다.
  const ResponsiveContainer.text({
    super.key,
    required this.child,
    this.padding,
    this.backgroundColor,
  }) : maxWidth = defaultTextWidth;

  /// 이미지 등 미디어를 포함한 폼 화면용 최대 너비([defaultMediaFormWidth])를 적용하는 [ResponsiveContainer]를 생성합니다.
  const ResponsiveContainer.mediaForm({
    super.key,
    required this.child,
    this.padding,
    this.backgroundColor,
  }) : maxWidth = defaultMediaFormWidth;

  @override
  Widget build(BuildContext context) {
    final Widget content = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    final Color effectiveBackgroundColor =
        backgroundColor ?? Theme.of(context).scaffoldBackgroundColor;

    return ColoredBox(
      color: effectiveBackgroundColor,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: content,
        ),
      ),
    );
  }
}
