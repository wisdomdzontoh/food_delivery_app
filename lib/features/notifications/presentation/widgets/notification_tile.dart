/*
 * notification_tile.dart - one inbox row: icon or photo, title, text,
 * time, and an unread dot.
 **/
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/utils/formatters.dart';
import 'package:food_delivery_app/core/widgets/app_network_image.dart';
import 'package:food_delivery_app/features/notifications/domain/app_notification.dart';

/*
 * NotificationTile - unread rows get a pale orange background.
 **/
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  /*
   * _style - icon and accent per type.
   **/
  (IconData, Color) get _style => switch (notification.type) {
    NotificationType.order => (Icons.receipt_long_outlined, AppColors.accentGold),
    NotificationType.delivery => (Icons.delivery_dining, AppColors.success),
    NotificationType.offer => (Icons.local_offer_outlined, AppColors.primary),
    NotificationType.system => (Icons.shield_outlined, AppColors.accentIndigo),
  };

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _style;
    final n = notification;
    return Semantics(
      label: n.read ? null : 'Unread',
      child: Material(
        color: n.read ? AppColors.white : AppColors.primaryPale.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.md - 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                n.imageUrl != null
                    ? AppNetworkImage(
                        url: n.imageUrl!,
                        width: AppSizes.avatarMd,
                        height: AppSizes.avatarMd,
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      )
                    : CircleAvatar(
                        radius: AppSizes.avatarMd / 2,
                        backgroundColor: color.withValues(alpha: 0.12),
                        child: Icon(icon, color: color),
                      ),
                const SizedBox(width: AppSizes.md - 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              n.title,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textHeading,
                                fontWeight: n.read
                                    ? FontWeight.w400
                                    : FontWeight.w700,
                              ),
                            ),
                          ),
                          if (!n.read)
                            Container(
                              width: AppSizes.sm,
                              height: AppSizes.sm,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.xs),
                      Text(
                        n.body,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textBody,
                        ),
                      ),
                      const SizedBox(height: AppSizes.xs + 2),
                      Text(
                        Formatters.shortDateTime(n.receivedAt),
                        style: AppTextStyles.label.copyWith(
                          fontSize: 12,
                          color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
