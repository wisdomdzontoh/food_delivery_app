/*
 * notifications_controller.dart - inbox state: read flags, dismiss.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/features/notifications/data/demo_notifications.dart';
import 'package:food_delivery_app/features/notifications/domain/app_notification.dart';

final notificationsProvider =
    NotifierProvider<NotificationsController, List<AppNotification>>(
      NotificationsController.new,
    );

/*
 * unreadNotificationsProvider - badge count on the Profile menu.
 **/
final unreadNotificationsProvider = Provider<int>(
  (ref) => ref.watch(notificationsProvider).where((n) => !n.read).length,
);

/*
 * NotificationsController - newest first.
 **/
class NotificationsController extends Notifier<List<AppNotification>> {
  @override
  List<AppNotification> build() => demoNotifications(DateTime.now());

  void markRead(String id) => state = [
    for (final n in state) n.id == id ? n.markRead() : n,
  ];

  void markAllRead() => state = [for (final n in state) n.markRead()];

  /*
   * dismiss - returns the removed item and its index so the screen
   * can offer UNDO.
   **/
  (AppNotification, int)? dismiss(String id) {
    final index = state.indexWhere((n) => n.id == id);
    if (index == -1) return null;
    final removed = state[index];
    state = [...state]..removeAt(index);
    return (removed, index);
  }

  void restore(AppNotification item, int index) {
    final next = [...state];
    next.insert(index.clamp(0, next.length), item);
    state = next;
  }
}
