class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderRole,
    required this.isSystem,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final String senderRole;
  final bool isSystem;
  final String message;
  final DateTime createdAt;
}
