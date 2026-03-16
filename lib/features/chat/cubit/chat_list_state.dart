import 'package:equatable/equatable.dart';
import 'package:swan_match/features/chat/model/chat_model.dart';

class ChatListState extends Equatable {
  final bool isLoading;
  final List<ChatModel> chats;
  final String? error;

  const ChatListState({
    this.isLoading = false,
    this.chats = const [],
    this.error,
  });

  ChatListState copyWith({
    bool? isLoading,
    List<ChatModel>? chats,
    String? error,
  }) {
    return ChatListState(
      isLoading: isLoading ?? this.isLoading,
      chats: chats ?? this.chats,
      error: error,
    );
  }

  @override
  List<Object?> get props => [isLoading, chats, error];
}