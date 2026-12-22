/*
 * supabase_chat_repository.dart - order chat on public.chat_messages
 * with realtime. Courier replies come from the server (tick() for now,
 * the courier app later).
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:food_delivery_app/core/backend/supabase_guard.dart';
import 'package:food_delivery_app/core/backend/supabase_providers.dart';
import 'package:food_delivery_app/features/orders/domain/chat_message.dart';

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepository(ref.watch(supabaseClientProvider)),
);

/*
 * ChatRepository - small enough that no interface is needed yet.
 **/
class ChatRepository {
  const ChatRepository(this._client);

  final SupabaseClient _client;

  /*
   * watch - full history, oldest first, re-emitted on every change.
   **/
  Stream<List<ChatMessage>> watch(String orderId) => _client
      .from('chat_messages')
      .stream(primaryKey: ['id'])
      .eq('order_id', orderId)
      .order('sent_at', ascending: true)
      .map((rows) => rows.map(_message).toList());

  Future<void> send(String orderId, String text) => supabaseGuard(
    () => _client.from('chat_messages').insert({
      'order_id': orderId,
      'body': text,
    }),
  );

  static ChatMessage _message(Map<String, dynamic> row) => ChatMessage(
    id: row['id'] as String,
    text: row['body'] as String,
    sentAt: DateTime.parse(row['sent_at'] as String).toLocal(),
    fromMe: !(row['from_courier'] as bool),
    read: row['read_at'] != null,
  );
}
