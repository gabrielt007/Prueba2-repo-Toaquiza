import '../entities/chat_message.dart';
import '../repositories/chat_message_repository.dart';

class WatchChatMessages {
  const WatchChatMessages(this._repository);

  final ChatMessageRepository _repository;

  Stream<List<ChatMessage>> call() => _repository.watchMessages();
}
