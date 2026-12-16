import '../entities/system_chat_message.dart';
import '../repositories/chat_message_repository.dart';

class ReportMountaineerSafe {
  const ReportMountaineerSafe(this._repository);

  final ChatMessageRepository _repository;

  Future<SystemChatMessage> call() {
    return _repository.sendSystemMessage('El andinista está bien.');
  }
}
