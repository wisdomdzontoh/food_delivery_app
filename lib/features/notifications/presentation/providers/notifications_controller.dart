/*
 * notifications_controller.dart - live inbox: read flags, dismiss.
 * Changes show instantly (optimistic) and are sent to the server; the
 * realtime stream then confirms them.
 **/
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/features/auth/presentation/providers/session_provider.dart';
import 'package:food_delivery_app/features/notifications/data/supabase_notifications_repository.dart';
import 'package:food_delivery_app/features/notifications/domain/app_notification.dart';
import 'package:food_delivery_app/features/notifications/domain/notifications_repository.dart';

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
 * NotificationsController - newest first. Server failures are ignored
 * here on purpose: the next stream event restores the true state.
 **/
class NotificationsController extends Notifier<List<AppNotification>> {
  @override
  List<AppNotification> build() {
    ref.watch(sessionUserIdProvider);
    final sub = ref
        .watch(notificationsRepositoryProvider)
        .watch()
        .listen((items) => state = items, onError: (Object _) {});
    ref.onDispose(sub.cancel);
    return const [];
  }

  void markRead(String id) {
    state = [for (final n in state) n.id == id ? n.markRead() : n];
    _send((repo) => repo.markRead(id));
  }

  void markAllRead() {
    state = [for (final n in state) n.markRead()];
    _send((repo) => repo.markAllRead());
  }

  /*
   * dismiss - returns the removed item and its index so the screen
   * can offer UNDO.
   **/
  (AppNotification, int)? dismiss(String id) {
    final index = state.indexWhere((n) => n.id == id);
    if (index == -1) return null;
    final removed = state[index];
    state = [...state]..removeAt(index);
    _send((repo) => repo.delete(id));
    return (removed, index);
  }

  void restore(AppNotification item, int index) {
    final next = [...state];
    next.insert(index.clamp(0, next.length), item);
    state = next;
    _send((repo) => repo.restore(item));
  }

  void _send(Future<void> Function(NotificationsRepository repo) call) {
    unawaited(
      call(ref.read(notificationsRepositoryProvider)).catchError((Object _) {}),
    );
  }
}
