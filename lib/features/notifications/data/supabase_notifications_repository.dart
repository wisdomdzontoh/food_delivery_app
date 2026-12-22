/*
 * supabase_notifications_repository.dart - public.notifications with
 * realtime. Rows are created by database triggers (sign up, order
 * events), so the inbox fills by itself.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:food_delivery_app/core/backend/supabase_guard.dart';
import 'package:food_delivery_app/core/backend/supabase_providers.dart';
import 'package:food_delivery_app/features/notifications/domain/app_notification.dart';
import 'package:food_delivery_app/features/notifications/domain/notifications_repository.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => SupabaseNotificationsRepository(ref.watch(supabaseClientProvider)),
);

/*
 * SupabaseNotificationsRepository - RLS limits rows to the caller.
 **/
class SupabaseNotificationsRepository implements NotificationsRepository {
  const SupabaseNotificationsRepository(this._client);

  final SupabaseClient _client;

  @override
  Stream<List<AppNotification>> watch() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return Stream.value(const []);
    return _client
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(100)
        .map((rows) => rows.map(_fromRow).toList());
  }

  @override
  Future<void> markRead(String id) => supabaseGuard(
    () => _client.from('notifications').update({'read': true}).eq('id', id),
  );

  @override
  Future<void> markAllRead() {
    final userId = _client.auth.currentUser?.id ?? '';
    return supabaseGuard(
      () => _client
          .from('notifications')
          .update({'read': true})
          .eq('user_id', userId)
          .eq('read', false),
    );
  }

  @override
  Future<void> delete(String id) => supabaseGuard(
    () => _client.from('notifications').delete().eq('id', id),
  );

  @override
  Future<void> restore(AppNotification n) => supabaseGuard(
    () => _client.from('notifications').insert({
      'id': n.id,
      'type': n.type.name,
      'title': n.title,
      'body': n.body,
      'order_id': n.orderId,
      'image_url': n.imageUrl,
      'read': n.read,
      'created_at': n.receivedAt.toUtc().toIso8601String(),
    }),
  );

  static AppNotification _fromRow(Map<String, dynamic> row) => AppNotification(
    id: row['id'] as String,
    type: NotificationType.values.firstWhere(
      (t) => t.name == row['type'],
      orElse: () => NotificationType.system,
    ),
    title: row['title'] as String,
    body: row['body'] as String,
    receivedAt: DateTime.parse(row['created_at'] as String).toLocal(),
    read: row['read'] as bool,
    orderId: row['order_id'] as String?,
    imageUrl: row['image_url'] as String?,
  );
}
