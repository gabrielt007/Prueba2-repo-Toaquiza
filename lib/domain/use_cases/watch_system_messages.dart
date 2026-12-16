import '../entities/system_chat_message.dart';
import '../repositories/chat_message_repository.dart';

class WatchSystemMessages {
  const WatchSystemMessages(this._repository);

  final ChatMessageRepository _repository;

  Stream<List<SystemChatMessage>> call() {
    return _repository.watchSystemMessages();
  }
}
