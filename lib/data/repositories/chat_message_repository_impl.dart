import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/system_chat_message.dart';
import '../../domain/repositories/chat_message_repository.dart';

class ChatMessageRepositoryImpl implements ChatMessageRepository {
  const ChatMessageRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<SystemChatMessage> sendSystemMessage(String message) async {
    final row = await _client
        .from('chat_messages')
        .insert({
          'sender_role': 'sistema',
          'is_system': true,
          'message': message,
        })
        .select()
        .single();
    return SystemChatMessage(
      id: row['id'] as String,
      message: row['message'] as String,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  @override
  Stream<List<SystemChatMessage>> watchSystemMessages() {
    return _client
        .from('chat_messages')
        .stream(primaryKey: ['id'])
        .order('created_at')
        .map(
          (rows) => rows
              .where((row) => row['is_system'] == true)
              .map(
                (row) => SystemChatMessage(
                  id: row['id'] as String,
                  message: row['message'] as String,
                  createdAt: DateTime.parse(row['created_at'] as String),
                ),
              )
              .toList(growable: false),
        );
  }
}
