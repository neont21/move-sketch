import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/enums/notification_type.dart';
import '../../../domain/models/social/app_notification.dart';
import '../../../routing/routes.dart';
import '../../../utils/date_time_utils.dart';
import '../../core/widgets/user_avatar.dart';

class NotificationCard extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
  });

  String? get _destinationRoute {
    switch (notification.type) {
      case NotificationType.comment:
      case NotificationType.reply:
      case NotificationType.cheer:
      case NotificationType.sketch:
        if (notification.targetSketchId != null) {
          return Routes.feedNotificationPost(notification.targetSketchId!);
        }
        return null;
      case NotificationType.requestFriend:
      case NotificationType.acceptFriend:
        return Routes.feedNotificationProfile(notification.sender.username);
      case NotificationType.reminder:
        return Routes.sessionStart;
      case NotificationType.notice:
        if (notification.targetNoticeId != null) {
          return Routes.feedNotificationNotice(notification.targetNoticeId!);
        }
        return null;
      case NotificationType.unknown:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    final bool isNotice = notification.type == NotificationType.notice;

    return ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: notification.isRead
              ? colorScheme.outline.withValues(alpha: 0.5)
              : colorScheme.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      tileColor: notification.isRead
          ? colorScheme.surface
          : colorScheme.secondaryContainer.withValues(alpha: 0.5),
      onTap: () {
        onTap();
        final route = _destinationRoute;
        if (route != null) {
          context.go(route);
        }
      },
      leading: isNotice
          ? Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.campaign_rounded,
                size: 22,
                color: colorScheme.tertiaryContainer,
              ),
            )
          : UserAvatar(
              username: notification.sender.username,
              imageUrl: notification.sender.imageUrl,
            ),
      title: isNotice
          ? Text(
              notification.noticeTitle ?? notification.type.notification,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.tertiary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            )
          : Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: notification.sender.nickname,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(
                    text: notification.type.notification,
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
      subtitle: Text(
        notification.createdAt.formattedFeedTime,
        style: textTheme.labelMedium,
      ),
    );
  }
}
