import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swan_match/features/chat/data/chat_Repository.dart';
import 'package:swan_match/features/chat/model/chat_model.dart';
import 'chat_list_state.dart';

class ChatListCubit extends Cubit<ChatListState> {
  final ChatRepository repository;

  ChatListCubit(this.repository) : super(const ChatListState());

  Future<void> fetchChats() async {
    try {
      emit(state.copyWith(isLoading: true));

      final chats = await repository.getChats();

      emit(state.copyWith(isLoading: false, chats: chats));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  void updateLastMessage({
    required String conversationId,
    required String message,
    required DateTime time,
  }) {
    final updatedChats = List<ChatModel>.from(state.chats);

    final index = updatedChats.indexWhere(
      (c) => c.conversationId == conversationId,
    );

    if (index == -1) return;

    final chat = updatedChats[index];

    updatedChats[index] = ChatModel(
      conversationId: chat.conversationId,
      matchId: chat.matchId,
      startedAt: chat.startedAt,
      userId: chat.userId,
      fullName: chat.fullName,
      profilePhoto: chat.profilePhoto,
      lastMessage: message,
      lastMessageTime: time,
    );

    /// move updated chat to top
    final updatedChat = updatedChats.removeAt(index);
    updatedChats.insert(0, updatedChat);

    emit(state.copyWith(chats: updatedChats));
  }
}
