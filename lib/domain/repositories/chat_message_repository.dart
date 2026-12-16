import '../entities/system_chat_message.dart';

abstract interface class ChatMessageRepository {
  Future<SystemChatMessage> sendSystemMessage(String message);
  Stream<List<SystemChatMessage>> watchSystemMessages();
}
