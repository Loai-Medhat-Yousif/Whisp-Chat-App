import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:whisp/Models/messages_model.dart';
import 'package:flutter/material.dart';

part 'chat_messages_state.dart';

class ChatDetailCubit extends Cubit<ChatDetailState> {
  //* All Variables

  final SupabaseClient supabase = Supabase.instance.client;
  RealtimeChannel? _chatChannel;

  ChatDetailCubit() : super(ChatDetailLoading());

  //* Fetch all messages in a chat

  Future<void> fetchMessages(String chatId, String currentUserId) async {
    if (!isClosed) emit(ChatDetailLoading());
    try {
      final response = await supabase
          .from('messages')
          .select('*')
          .eq('chat_id', chatId)
          .order('created_at', ascending: true);

      final messages = response
          .map<MessageModel>(
            (json) => MessageModel.fromJson(json, currentUserId),
          )
          .toList();
      if (!isClosed) emit(ChatDetailLoaded(messages));

      startChatListener(chatId, currentUserId);
    } catch (e) {
      if (!isClosed) emit(ChatDetailError('Failed to load messages: $e'));
    }
  }

  //* Send a message

  Future<void> sendMessage(
    String chatId,
    String senderId,
    String receiverId,
    String content,
  ) async {
    if (content.trim().isEmpty) return;

    try {
      await supabase.from('messages').insert({
        'chat_id': chatId,
        'sender_id': senderId,
        'receiver_id': receiverId,
        'content': content,
        'is_read': false,
        'message_status': 'sent',
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      if (!isClosed) emit(ChatDetailError('Failed to send message: $e'));
    }
  }

  //* Mark as read

  Future<void> markMessagesAsRead(String? chatId, String? receiverId) async {
    if (chatId == null || receiverId == null) return;

    try {
      await supabase
          .from('messages')
          .update({'is_read': true, 'message_status': 'read'})
          .eq('chat_id', chatId)
          .eq('receiver_id', receiverId)
          .eq('is_read', false);
    } catch (e) {
      debugPrint('Failed to mark messages as read: $e');
    }
  }

  //* Listen for realtime message updates

  void startChatListener(String chatId, String currentUserId) {
    _chatChannel?.unsubscribe();

    _chatChannel = supabase
        .channel('public:messages_chat_$chatId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'chat_id',
            value: chatId,
          ),
          callback: (payload) {
            final newMessage = payload.newRecord;
            if (state is ChatDetailLoaded) {
              final messages = List<MessageModel>.from(
                (state as ChatDetailLoaded).messages,
              )..add(MessageModel.fromJson(newMessage, currentUserId));
              emit(ChatDetailLoaded(messages));
            }
          },
        )
        .subscribe();
  }

  //* Delete a specific message

  Future<void> deleteMessage(String messageId) async {
    try {
      await supabase.from('messages').delete().eq('id', messageId);
      if (state is ChatDetailLoaded) {
        final currentMessages = List<MessageModel>.from(
          (state as ChatDetailLoaded).messages,
        )..removeWhere((msg) => msg.id == messageId);

        emit(ChatDetailLoaded(currentMessages));
      }
    } catch (e) {
      emit(ChatDetailError('Failed to delete message: $e'));
    }
  }

  

  @override
  Future<void> close() {
    _chatChannel?.unsubscribe();
    return super.close();
  }
}
