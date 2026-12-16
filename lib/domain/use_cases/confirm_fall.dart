import '../entities/fall_event.dart';
import '../entities/system_chat_message.dart';
import '../repositories/chat_message_repository.dart';
import '../repositories/fall_event_repository.dart';
import '../repositories/location_repository.dart';

class ConfirmFall {
  const ConfirmFall(
    this._locationRepository,
    this._fallEventRepository,
    this._chatMessageRepository,
  );

  final LocationRepository _locationRepository;
  final FallEventRepository _fallEventRepository;
  final ChatMessageRepository _chatMessageRepository;

  Future<SystemChatMessage> call({required bool isSimulated}) async {
    final position = await _locationRepository.getCurrentPosition();
    await _fallEventRepository.saveConfirmedFall(
      FallEvent(
        position: position,
        isSimulated: isSimulated,
        details: 'Caída confirmada: el andinista no respondió a la cuenta regresiva.',
      ),
    );
    return _chatMessageRepository.sendSystemMessage(
      'ALERTA: El andinista no respondió y se confirmó una posible caída.',
    );
  }
}
