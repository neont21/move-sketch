import 'package:material_ui/material_ui.dart';

import '../../../utils/exceptions.dart';

/// 오류 안내 문구와 선택적 재시도 버튼을 중앙에 배치하는 공용 오류 상태 위젯입니다.
class ErrorRetryView extends StatelessWidget {
  /// 화면에 표시할 오류 안내 메시지.
  final String errorMessage;

  /// 재시도 버튼을 눌렀을 때 실행할 콜백.
  final VoidCallback? onRetry;

  /// 재시도 버튼에 표시할 문구.
  final String retryButtonText;

  const ErrorRetryView({
    super.key,
    required this.errorMessage,
    this.onRetry,
    this.retryButtonText = '다시 시도',
  });

  /// 예외 객체([error])에서 사용자 안내 메시지를 추출하고, [NotFoundException]이 아닌 경우에만 재시도 버튼을 노출하는 [ErrorRetryView]를 생성합니다.
  factory ErrorRetryView.fromError({
    Key? key,
    required Object error,
    VoidCallback? onRetry,
    String defaultMessage = '데이터를 불러오는 중 오류가 발생했습니다.',
    String retryButtonText = '다시 시도',
  }) {
    final String message = error is AppException
        ? error.message
        : defaultMessage;

    final bool isNotFound = error is NotFoundException;

    return ErrorRetryView(
      key: key,
      errorMessage: message,
      onRetry: isNotFound ? null : onRetry,
      retryButtonText: retryButtonText,
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              errorMessage,
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(onPressed: onRetry, child: Text(retryButtonText)),
            ],
          ],
        ),
      ),
    );
  }
}
