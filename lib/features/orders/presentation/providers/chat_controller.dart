/*
 * chat_controller.dart - live messages for one order's courier chat,
 * plus the send action.
 **/
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/core/state/async_action_notifier.dart';
import 'package:food_delivery_app/features/orders/data/supabase_chat_repository.dart';
import 'package:food_delivery_app/features/orders/domain/chat_message.dart';

/*
 * chatProvider - keyed by order id; the socket closes with the screen.
 **/
final chatProvider = StreamProvider.autoDispose
    .family<List<ChatMessage>, String>(
      (ref, orderId) => ref.watch(chatRepositoryProvider).watch(orderId),
    );

final sendMessageProvider =
    AsyncNotifierProvider.autoDispose<SendMessageController, void>(
      SendMessageController.new,
    );

/*
 * SendMessageController - the new bubble arrives via the stream.
 **/
class SendMessageController extends AsyncActionNotifier {
  Future<bool> send(String orderId, String text) {
    final value = text.trim();
    if (value.isEmpty) return Future.value(false);
    return run(() => ref.read(chatRepositoryProvider).send(orderId, value));
  }
}
