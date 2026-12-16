import '../entities/chat_message.dart';
import '../repositories/chat_message_repository.dart';

class ReportMountaineerSafe {
  const ReportMountaineerSafe(this._repository);

  final ChatMessageRepository _repository;

  Future<ChatMessage> call() {
    return _repository.sendSystemMessage('El andinista está bien.');
  }
}
