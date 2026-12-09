import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../routing/routes.dart';
import '../../../utils/exceptions.dart';
import '../../../utils/result.dart';
import '../../../utils/url_launcher_utils.dart';
import '../../auth/view_models/auth_viewmodel.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<PackageInfo> _getPackageInfo() => PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: Text('설정')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('기본 설정', style: textTheme.labelLarge),
              ListTile(
                onTap: () {
                  context.go(Routes.meSettingsAccount);
                },
                leading: Icon(
                  Icons.perm_identity,
                  color: colorScheme.tertiaryContainer,
                ),
                title: Text('계정 정보', style: textTheme.bodyLarge),
                trailing: Icon(
                  Icons.chevron_right,
                  color: colorScheme.tertiaryContainer,
                ),
              ),
              ListTile(
                onTap: () {
                  context.go(Routes.meSettingsCharacter);
                },
                leading: Icon(Icons.pets, color: colorScheme.tertiaryContainer),
                title: Text('내 캐릭터', style: textTheme.bodyLarge),
                trailing: Row(
                  spacing: 8,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      currentUser?.selectedCharacter.label ?? '',
                      style: textTheme.bodyMedium?.copyWith(
                        color: textTheme.labelMedium?.color,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: colorScheme.tertiaryContainer,
                    ),
                  ],
                ),
              ),
              ListTile(
                onTap: () {
                  context.go(Routes.meSettingsNotifications);
                },
                leading: Icon(
                  Icons.notifications_outlined,
                  color: colorScheme.tertiaryContainer,
                ),
                title: Text('푸시 알림', style: textTheme.bodyLarge),
                trailing: Icon(
                  Icons.chevron_right,
                  color: colorScheme.tertiaryContainer,
                ),
              ),
              ListTile(
                onTap: () {
                  context.go(Routes.meSettingsBlocked);
                },
                leading: Icon(
                  Icons.block,
                  color: colorScheme.tertiaryContainer,
                ),
                title: Text('차단한 사용자 관리', style: textTheme.bodyLarge),
                trailing: Icon(
                  Icons.chevron_right,
                  color: colorScheme.tertiaryContainer,
                ),
              ),
              const SizedBox(height: 16),
              Text('앱 정보', style: textTheme.labelLarge),
              ListTile(
                onTap: () async {
                  final result = await UrlLauncherUtils.openExternalUrl(
                    UrlLauncherUtils.noticesWebUrl,
                    inApp: true,
                  );
                  if (!context.mounted) {
                    return;
                  }
                  switch (result) {
                    case Ok():
                      break;
                    case Error(:final error):
                      final String errorMessage = error is AppException
                          ? error.message
                          : '공지사항을 열 수 없습니다.';
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(errorMessage),
                          backgroundColor: colorScheme.error,
                        ),
                      );
                  }
                },
                title: Text('공지사항', style: textTheme.bodyMedium),
                trailing: Icon(
                  Icons.chevron_right,
                  color: colorScheme.tertiaryContainer,
                ),
              ),
              ListTile(
                onTap: () {
                  context.push(Routes.meSettingsInquiry);
                },
                title: Text('문의 및 버그 제보', style: textTheme.bodyMedium),
                trailing: Icon(
                  Icons.chevron_right,
                  color: colorScheme.tertiaryContainer,
                ),
              ),
              ListTile(
                onTap: () async {
                  final result = await UrlLauncherUtils.openExternalUrl(
                    UrlLauncherUtils.privacyWebUrl,
                    inApp: true,
                  );
                  if (!context.mounted) {
                    return;
                  }
                  switch (result) {
                    case Ok():
                      break;
                    case Error(:final error):
                      final String errorMessage = error is AppException
                          ? error.message
                          : '개인정보처리방침을 열 수 없습니다.';
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(errorMessage),
                          backgroundColor: colorScheme.error,
                        ),
                      );
                  }
                },
                title: Text('개인정보처리방침', style: textTheme.bodyMedium),
                trailing: Icon(
                  Icons.chevron_right,
                  color: colorScheme.tertiaryContainer,
                ),
              ),
              ListTile(
                onTap: () async {
                  final result = await UrlLauncherUtils.openExternalUrl(
                    UrlLauncherUtils.termsWebUrl,
                    inApp: true,
                  );
                  if (!context.mounted) {
                    return;
                  }
                  switch (result) {
                    case Ok():
                      break;
                    case Error(:final error):
                      final String errorMessage = error is AppException
                          ? error.message
                          : '이용약관을 열 수 없습니다.';
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(errorMessage),
                          backgroundColor: colorScheme.error,
                        ),
                      );
                  }
                },
                title: Text('이용약관', style: textTheme.bodyMedium),
                trailing: Icon(
                  Icons.chevron_right,
                  color: colorScheme.tertiaryContainer,
                ),
              ),
              ListTile(
                onTap: () {
                  context.push(Routes.license);
                },
                title: Text('오픈소스 라이선스', style: textTheme.bodyMedium),
                trailing: Icon(
                  Icons.chevron_right,
                  color: colorScheme.tertiaryContainer,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FutureBuilder<PackageInfo>(
                    future: _getPackageInfo(),
                    builder: (context, snapshot) {
                      final PackageInfo info;
                      if (snapshot.hasError || !snapshot.hasData) {
                        return const SizedBox.shrink();
                      }
                      info = snapshot.data!;
                      return Text(
                        'v${info.version}',
                        style: textTheme.labelSmall,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
