/*
 * chat_controller.dart - messages for the open courier chat.
 * Demo: seeded history and an automatic courier reply. The backend
 * version will listen to a realtime channel inside this class.
 **/
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:food_delivery_app/features/orders/domain/chat_message.dart';

final chatProvider =
    NotifierProvider.autoDispose<ChatController, List<ChatMessage>>(
      ChatController.new,
    );

/*
 * ChatController - oldest message first.
 **/
class ChatController extends Notifier<List<ChatMessage>> {
  static const Duration replyDelay = Duration(seconds: 2);

  Timer? _reply;

  @override
  List<ChatMessage> build() {
    ref.onDispose(() => _reply?.cancel());
    final now = DateTime.now();
    ChatMessage msg(int id, String text, int minutesAgo, bool mine) =>
        ChatMessage(
          id: '$id',
          text: text,
          sentAt: now.subtract(Duration(minutes: minutesAgo)),
          fromMe: mine,
          read: true,
        );
    return [
      msg(1, 'Are you coming?', 3, true),
      msg(2, 'Hey, congratulations on your order!', 2, false),
      msg(3, 'Hey, where are you now?', 2, true),
      msg(4, "I'm coming, just wait ...", 1, false),
      msg(5, 'Hurry up, man', 0, true),
    ];
  }

  /*
   * send - appends the user's message and schedules a reply.
   **/
  void send(String text) {
    final value = text.trim();
    if (value.isEmpty) return;
    state = [
      ...state,
      ChatMessage(
        id: 'm${DateTime.now().microsecondsSinceEpoch}',
        text: value,
        sentAt: DateTime.now(),
        fromMe: true,
      ),
    ];
    _reply?.cancel();
    _reply = Timer(replyDelay, _courierReply);
  }

  /*
   * _courierReply - marks sent messages read and answers.
   **/
  void _courierReply() {
    state = [
      for (final m in state)
        m.fromMe && !m.read
            ? ChatMessage(
                id: m.id,
                text: m.text,
                sentAt: m.sentAt,
                fromMe: true,
                read: true,
              )
            : m,
      ChatMessage(
        id: 'r${DateTime.now().microsecondsSinceEpoch}',
        text: 'Got it! I will be there in a few minutes.',
        sentAt: DateTime.now(),
        fromMe: false,
      ),
    ];
  }
}
