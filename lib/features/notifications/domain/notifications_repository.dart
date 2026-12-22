/*
 * notifications_repository.dart - the user's inbox.
 **/
import 'package:food_delivery_app/features/notifications/domain/app_notification.dart';

/*
 * NotificationsRepository - [watch] emits the full inbox, newest
 * first, whenever it changes on the server.
 **/
abstract interface class NotificationsRepository {
  Stream<List<AppNotification>> watch();

  Future<void> markRead(String id);

  Future<void> markAllRead();

  Future<void> delete(String id);

  // Undo for a swipe-dismiss: puts the same row back.
  Future<void> restore(AppNotification item);
}

/*
 * MemoryNotificationsRepository - in-memory inbox for tests.
 **/
class MemoryNotificationsRepository implements NotificationsRepository {
  MemoryNotificationsRepository(this.items);

  List<AppNotification> items;

  @override
  Stream<List<AppNotification>> watch() => Stream.value(items);

  @override
  Future<void> markRead(String id) async =>
      items = [for (final n in items) n.id == id ? n.markRead() : n];

  @override
  Future<void> markAllRead() async =>
      items = [for (final n in items) n.markRead()];

  @override
  Future<void> delete(String id) async =>
      items = [for (final n in items) if (n.id != id) n];

  @override
  Future<void> restore(AppNotification item) async => items = [...items, item]
    ..sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
}
