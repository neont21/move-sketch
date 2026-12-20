import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/social/user.dart';
import '../../../routing/routes.dart';
import '../../auth/view_models/auth_viewmodel.dart';
import '../../feed/widgets/report_dialog.dart';
import '../../friends/widgets/friendship_action_handler.dart';
import 'system_alert_dialog.dart';

/// 게시물 또는 댓글의 더보기 버튼과 권한별 하단 액션 시트를 제공하는 위젯입니다.
class BottomSheetButton extends ConsumerWidget {
  /// 대상 콘텐츠(게시물 또는 댓글)의 작성자 요약 정보.
  final UserSummary author;

  /// 댓글인 경우 원글 게시물 작성자 요약 정보. (게시물 작성자의 댓글 삭제 권한 판별용)
  final UserSummary? sketchAuthorIfComment;

  /// 게시물 대상 액션일 때 전달하는 스케치 게시물 식별자.
  final String? sketchIdIfPost;

  /// 댓글 대상 액션일 때 전달하는 댓글 식별자.
  final String? commentIdIfComment;

  /// 사용자가 삭제를 확정했을 때 호출되는 콜백.
  final VoidCallback? onDelete;

  const BottomSheetButton({
    super.key,
    required this.author,
    this.sketchAuthorIfComment,
    this.sketchIdIfPost,
    this.commentIdIfComment,
    this.onDelete,
  });

  // 현재 로그인 사용자와 작성자·원글 소유자 관계를 판별해 노출할 메뉴 항목을 구성합니다.
  List<ListTile> _buildItems(
    BuildContext rootContext,
    BuildContext sheetContext,
    WidgetRef ref,
    UserSummary currentUser,
  ) {
    final ColorScheme colorScheme = Theme.of(rootContext).colorScheme;
    final bool isAuthorDeleted = author.username.startsWith('deleted_');
    final bool isAuthor = author.uid == currentUser.uid;
    final bool isPostOwner = sketchAuthorIfComment?.uid == currentUser.uid;

    final List<ListTile> menuItems = [];

    if (isAuthor || isPostOwner) {
      if (sketchIdIfPost != null) {
        menuItems.add(
          ListTile(
            title: const Text('편집하기'),
            onTap: () {
              sheetContext.pop();
              rootContext.push(Routes.sessionEdit(sketchIdIfPost!));
            },
          ),
        );
      }
      menuItems.add(
        ListTile(
          title: Text('삭제하기', style: TextStyle(color: colorScheme.error)),
          onTap: () {
            sheetContext.pop();
            showDialog(
              context: rootContext,
              builder: (dialogContext) => Dialog(
                child: SystemAlertDialog(
                  title: '정말 삭제하시겠습니까?',
                  description: commentIdIfComment != null
                      ? '댓글을 삭제하면 되돌릴 수 없습니다.'
                      : '스케치를 삭제하면 되돌릴 수 없습니다.\n기록 탭의 데이터는 사라지지 않습니다.',
                  confirmText: '삭제',
                  onConfirm: () {
                    dialogContext.pop();
                    onDelete?.call();
                  },
                ),
              ),
            );
          },
        ),
      );
    }

    if (!isAuthor) {
      menuItems.add(
        ListTile(
          title: Text('신고하기', style: TextStyle(color: colorScheme.error)),
          onTap: () {
            sheetContext.pop();
            showDialog(
              context: rootContext,
              builder: (dialogContext) => Dialog(
                child: ReportDialog(
                  targetUser: author,
                  reporter: currentUser,
                  sketchId: sketchIdIfPost,
                  commentId: commentIdIfComment,
                ),
              ),
            );
          },
        ),
      );
      if (!isAuthorDeleted) {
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
                        '차단하시면 더이상 ${author.nickname} (@${author.username}) 님의 프로필과 스케치를 볼 수 없어요.',
                    confirmText: '차단',
                    onConfirm: () async {
                      dialogContext.pop();
                      await FriendshipActionHandler.blockUser(
                        ref,
                        rootContext,
                        author,
                      );
                    },
                  ),
                ),
              );
            },
          ),
        );
      }
    }
    return menuItems;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final currentUser = ref.watch(currentUserProvider)?.toSummary();
    if (currentUser == null) {
      return const SizedBox.shrink();
    }

    return IconButton(
      onPressed: () {
        showModalBottomSheet(
          context: context,
          builder: (sheetContext) {
            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: _buildItems(context, sheetContext, ref, currentUser),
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
