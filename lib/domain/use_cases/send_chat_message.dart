import '../entities/chat_message.dart';
import '../entities/rescue_user.dart';
import '../repositories/chat_message_repository.dart';

class SendChatMessage {
  const SendChatMessage(this._repository);

  final ChatMessageRepository _repository;

  Future<ChatMessage> call({
    required String message,
    required UserRole senderRole,
  }) {
    return _repository.sendUserMessage(message, senderRole);
  }
}
