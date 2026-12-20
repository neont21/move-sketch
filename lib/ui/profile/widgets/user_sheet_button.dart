import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/social/user.dart';
import '../../../utils/result.dart';
import '../../auth/view_models/auth_viewmodel.dart';
import '../../core/widgets/system_alert_dialog.dart';
import '../../feed/widgets/report_dialog.dart';
import '../../friends/widgets/friendship_action_handler.dart';

/// 사용자 프로필 화면에서 친구 삭제, 신고, 차단 및 차단 해제 액션 시트를 제공하는 위젯입니다.
class UserSheetButton extends ConsumerWidget {
  /// 액션 대상 사용자 요약 정보.
  final UserSummary targetUser;

  /// 현재 로그인 사용자와 대상 사용자의 친구 여부.
  final bool isFriend;

  /// 현재 로그인 사용자가 대상 사용자를 차단했는지 여부.
  final bool isBlocked;

  const UserSheetButton({
    super.key,
    required this.targetUser,
    required this.isFriend,
    this.isBlocked = false,
  });

  /// 대상 사용자와의 관계 상태에 맞는 하단 시트 메뉴 항목 목록을 생성합니다.
  List<ListTile> buildBottomSheet(
    BuildContext rootContext,
    BuildContext sheetContext,
    WidgetRef ref,
  ) {
    final ColorScheme colorScheme = Theme.of(rootContext).colorScheme;
    final List<ListTile> menuItems = [];

    if (isFriend) {
      menuItems.add(
        ListTile(
          title: const Text('친구 삭제'),
          onTap: () {
            sheetContext.pop();
            showDialog(
              context: rootContext,
              builder: (dialogContext) => Dialog(
                child: SystemAlertDialog(
                  title: '정말 삭제하시겠습니까?',
                  description:
                      '삭제하시면 다시 친구가 될 때까지 ${targetUser.nickname} (@${targetUser.username}) 님의 스케치를 볼 수 없어요.',
                  confirmText: '삭제',
                  onConfirm: () async {
                    dialogContext.pop();
                    await FriendshipActionHandler.removeFriend(
                      ref,
                      rootContext,
                      targetUser,
                    );
                  },
                ),
              ),
            );
          },
        ),
      );
    }
    menuItems.add(
      ListTile(
        title: Text('신고하기', style: TextStyle(color: colorScheme.error)),
        onTap: () {
          sheetContext.pop();
          final currentUser = ref.read(currentUserProvider);
          if (currentUser != null) {
            showDialog(
              context: rootContext,
              builder: (dialogContext) => Dialog(
                child: ReportDialog(
                  targetUser: targetUser,
                  reporter: currentUser.toSummary(),
                ),
              ),
            );
          }
        },
      ),
    );
    if (isBlocked) {
      menuItems.add(
        ListTile(
          title: const Text('차단 해제'),
          onTap: () {
            sheetContext.pop();
            showDialog(
              context: rootContext,
              builder: (dialogContext) => Dialog(
                child: SystemAlertDialog(
                  title: '차단을 해제할까요?',
                  description: '차단을 해제하면 서로의 프로필을 다시 볼 수 있어요.',
                  confirmText: '차단 해제',
                  onConfirm: () async {
                    dialogContext.pop();
                    await FriendshipActionHandler.unblockUser(
                      ref,
                      rootContext,
                      targetUser,
                    );
                  },
                ),
              ),
            );
          },
        ),
      );
    } else {
      menuItems.add(
        ListTile(
          title: Text('차단하기', style: TextStyle(color: colorScheme.error)),
          onTap: () {
            sheetContext.pop();
            showDialog(
              context: rootContext,
              builder: (dialogContext) => Dialog(
                child: SystemAlertDialog(
                  title: '정말 차단하시겠습니까?',
                  description:
                      '차단하시면 더이상 ${targetUser.nickname} (@${targetUser.username}) 님의 프로필과 스케치를 볼 수 없어요.',
                  confirmText: '차단',
                  onConfirm: () async {
                    dialogContext.pop();
                    final result = await FriendshipActionHandler.blockUser(
                      ref,
                      rootContext,
                      targetUser,
                    );

                    switch (result) {
                      case Ok():
                        if (rootContext.mounted) {
                          rootContext.pop();
                        }
                      case Error():
                        break;
                    }
                  },
                ),
              ),
            );
          },
        ),
      );
    }

    return menuItems;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return IconButton(
      onPressed: () {
        showModalBottomSheet(
          context: context,
          builder: (sheetContext) {
            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: buildBottomSheet(context, sheetContext, ref),
              ),
            );
          },
        );
      },
      visualDensity: VisualDensity.compact,
      icon: Icon(Icons.more_horiz, color: colorScheme.tertiaryContainer),
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}
