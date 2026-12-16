import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/chat_message.dart';
import '../../domain/entities/rescue_user.dart';
import '../../domain/repositories/chat_message_repository.dart';

class ChatMessageRepositoryImpl implements ChatMessageRepository {
  const ChatMessageRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<ChatMessage> sendSystemMessage(String message) {
    return _insertMessage(
      senderRole: 'sistema',
      isSystem: true,
      message: message,
    );
  }

  @override
  Future<ChatMessage> sendUserMessage(String message, UserRole senderRole) {
    return _insertMessage(
      senderRole: switch (senderRole) {
        UserRole.mountaineer => 'andinista',
        UserRole.onDutyRescuer => 'rescatista',
      },
      isSystem: false,
      message: message,
    );
  }

  Future<ChatMessage> _insertMessage({
    required String senderRole,
    required bool isSystem,
    required String message,
  }) async {
    final row = await _client
        .from('chat_messages')
        .insert({
          'sender_role': senderRole,
          'is_system': isSystem,
          'message': message,
        })
        .select()
        .single();
    return _toEntity(row);
  }

  @override
  Stream<List<ChatMessage>> watchMessages() {
    return _client
        .from('chat_messages')
        .stream(primaryKey: ['id'])
        .order('created_at')
        .map((rows) => rows.map(_toEntity).toList(growable: false));
  }

  ChatMessage _toEntity(Map<String, dynamic> row) {
    return ChatMessage(
      id: row['id'] as String,
      senderRole: row['sender_role'] as String,
      isSystem: row['is_system'] as bool? ?? false,
      message: row['message'] as String,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}
