import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:sako_cafe/features/chat/domain/entities/message_entity.dart';
import 'package:sako_cafe/features/chat/domain/repositories/i_chat_repository.dart';

abstract class ChatEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadMessagesEvent extends ChatEvent {
  final String chatId;
  LoadMessagesEvent(this.chatId);
  @override
  List<Object?> get props => [chatId];
}

class SendMessageEvent extends ChatEvent {
  final String chatId;
  final String receiverId;
  final String messageText;
  SendMessageEvent({
    required this.chatId,
    required this.receiverId,
    required this.messageText,
  });
  @override
  List<Object?> get props => [chatId, receiverId, messageText];
}

abstract class ChatState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatMessagesLoaded extends ChatState {
  final List<MessageEntity> messages;
  ChatMessagesLoaded(this.messages);
  @override
  List<Object?> get props => [messages];
}

class ChatError extends ChatState {
  final String message;
  ChatError(this.message);
  @override
  List<Object?> get props => [message];
}

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final IChatRepository chatRepository;

  ChatBloc({required this.chatRepository}) : super(ChatInitial()) {
    on<LoadMessagesEvent>((event, emit) async {
      emit(ChatLoading());
      await emit.forEach<List<MessageEntity>>(
        chatRepository.getMessages(event.chatId),
        onData: (messages) => ChatMessagesLoaded(messages),
        onError: (error, stackTrace) => ChatError("فشل تحميل الرسائل: $error"),
      );
    });

    on<SendMessageEvent>((event, emit) async {
      final result = await chatRepository.sendMessage(
        chatId: event.chatId,
        receiverId: event.receiverId,
        messageText: event.messageText,
      );
      result.fold(
        (failure) => emit(ChatError(failure)),
        (_) => null,
      );
    });
  }
}
