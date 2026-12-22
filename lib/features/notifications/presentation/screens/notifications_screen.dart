/*
 * notifications_screen.dart - inbox grouped into Today / Earlier;
 * swipe to dismiss (with undo), tap to open.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:food_delivery_app/app/router/app_routes.dart';
import 'package:food_delivery_app/core/constants/app_sizes.dart';
import 'package:food_delivery_app/core/theme/app_colors.dart';
import 'package:food_delivery_app/core/theme/app_text_styles.dart';
import 'package:food_delivery_app/core/widgets/empty_state.dart';
import 'package:food_delivery_app/core/widgets/screen_top_bar.dart';
import 'package:food_delivery_app/features/notifications/domain/app_notification.dart';
import 'package:food_delivery_app/features/notifications/presentation/providers/notifications_controller.dart';
import 'package:food_delivery_app/features/notifications/presentation/widgets/notification_tile.dart';

/*
 * NotificationsScreen - builds one flat list of headers and tiles.
 **/
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  /*
   * _open - marks read, then follows the link (order -> tracking,
   * offer -> home).
   **/
  void _open(BuildContext context, WidgetRef ref, AppNotification n) {
    ref.read(notificationsProvider.notifier).markRead(n.id);
    final navigator = Navigator.of(context);
    switch (n.type) {
      case NotificationType.order || NotificationType.delivery
          when n.orderId != null:
        navigator.pushNamed(AppRoutes.tracking, arguments: n.orderId);
      case NotificationType.offer:
        navigator.popUntil((r) => r.settings.name == AppRoutes.home || r.isFirst);
      default:
        break;
    }
  }

  /*
   * _dismiss - removes and shows UNDO.
   **/
  void _dismiss(BuildContext context, WidgetRef ref, AppNotification n) {
    final controller = ref.read(notificationsProvider.notifier);
    final removed = controller.dismiss(n.id);
    if (removed == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Notification removed'),
          action: SnackBarAction(
            label: 'UNDO',
            textColor: AppColors.primaryLight,
            onPressed: () => controller.restore(removed.$1, removed.$2),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(notificationsProvider);
    final unread = ref.watch(unreadNotificationsProvider);
    final now = DateTime.now();
    bool isToday(DateTime d) =>
        d.year == now.year && d.month == now.month && d.day == now.day;
    final today = [for (final n in items) if (isToday(n.receivedAt)) n];
    final earlier = [for (final n in items) if (!isToday(n.receivedAt)) n];

    Widget tile(AppNotification n) => Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.sm),
      child: Dismissible(
        key: ValueKey(n.id),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => _dismiss(context, ref, n),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: AppSizes.lg),
          decoration: BoxDecoration(
            color: AppColors.error,
            borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          ),
          child: const Icon(Icons.delete_outline, color: AppColors.white),
        ),
        child: NotificationTile(
          notification: n,
          onTap: () => _open(context, ref, n),
        ),
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenTopBar(
              title: 'Notifications',
              actions: [
                if (unread > 0)
                  TextButton(
                    onPressed: () =>
                        ref.read(notificationsProvider.notifier).markAllRead(),
                    child: const Text('Mark all read', style: AppTextStyles.link),
                  ),
              ],
            ),
            Expanded(
              child: items.isEmpty
                  ? const EmptyState(
                      icon: Icons.notifications_none,
                      title: 'You are all caught up',
                      message: 'Order updates and offers will appear here.',
                    )
                  : ListView(
                      padding: const EdgeInsets.all(AppSizes.screenPadding - 8),
                      children: [
                        if (today.isNotEmpty) ...[
                          const _Header('TODAY'),
                          for (final n in today) tile(n),
                        ],
                        if (earlier.isNotEmpty) ...[
                          const _Header('EARLIER'),
                          for (final n in earlier) tile(n),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/*
 * _Header - small group label.
 **/
class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.sm,
        AppSizes.md,
        AppSizes.sm,
        AppSizes.sm,
      ),
      child: Text(text, style: AppTextStyles.label),
    );
  }
}
