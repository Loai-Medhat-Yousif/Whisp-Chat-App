part of 'chat_messages_cubit.dart';

abstract class ChatDetailState {}

class ChatDetailLoading extends ChatDetailState {}

class ChatDetailLoaded extends ChatDetailState {
  final List<MessageModel> messages;
  ChatDetailLoaded(this.messages);
}

class ChatDetailError extends ChatDetailState {
  final String message;
  ChatDetailError(this.message);
}
