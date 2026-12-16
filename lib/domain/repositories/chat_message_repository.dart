import '../entities/chat_message.dart';
import '../entities/rescue_user.dart';

abstract interface class ChatMessageRepository {
  Future<ChatMessage> sendSystemMessage(String message);
  Future<ChatMessage> sendUserMessage(String message, UserRole senderRole);
  Stream<List<ChatMessage>> watchMessages();
}
