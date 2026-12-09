import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/system/app_version_policy.dart';
import '../../../utils/exceptions.dart';
import '../../../utils/result.dart';
import '../../../utils/url_launcher_utils.dart';

/// 원격 앱 버전 정책에 따라 선택적 또는 강제 업데이트 안내와 스토어 이동을 제공하는 다이얼로그 위젯입니다.
class UpdateDialog extends StatelessWidget {
  /// 다이얼로그에 표시할 최신 앱 버전 정책.
  final AppVersionPolicy policy;

  /// 뒤로가기 및 닫기를 차단하는 강제 업데이트 여부.
  final bool isForceUpdate;

  const UpdateDialog({
    super.key,
    required this.policy,
    required this.isForceUpdate,
  });

  // 현재 플랫폼에 맞는 스토어 URL을 실행하고, 실패 시 스낵바로 오류를 안내합니다.
  Future<void> _handleUpdate(BuildContext context) async {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final messenger = ScaffoldMessenger.of(context);

    final bool isIOS = defaultTargetPlatform == TargetPlatform.iOS;
    final String? targetStoreUrl = isIOS
        ? policy.iosStoreUrl
        : policy.androidStoreUrl;

    final result = await UrlLauncherUtils.openStore(
      customStoreUrl: targetStoreUrl,
    );

    switch (result) {
      case Ok():
        break;
      case Error(:final error):
        final errorMessage = error is AppException
            ? error.message
            : '스토어로 이동 중 오류가 발생했습니다.';
        messenger.showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: colorScheme.error,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: !isForceUpdate,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(policy.title, style: textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              '최신 버전: v${policy.latestVersion}',
              style: textTheme.labelMedium,
            ),
            const SizedBox(height: 16),
            if (policy.releaseNotes.isNotEmpty) ...[
              Text(
                '업데이트 내용',
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxHeight: 180),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    policy.releaseNotes,
                    style: textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
            Row(
              children: [
                if (!isForceUpdate) ...[
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        '다음에 하기',
                        style: textTheme.labelLarge?.copyWith(
                          color: colorScheme.tertiaryContainer,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => _handleUpdate(context),
                      child: const Text('업데이트'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
