/*
 * chat_message.dart - one message between customer and courier.
 **/

/*
 * ChatMessage - [fromMe] decides bubble side and colour.
 **/
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.sentAt,
    required this.fromMe,
    this.read = false,
  });

  final String id;
  final String text;
  final DateTime sentAt;
  final bool fromMe;
  final bool read;
}
