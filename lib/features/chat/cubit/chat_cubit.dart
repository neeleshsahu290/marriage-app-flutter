import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swan_match/core/services/socket_service.dart';
import 'package:swan_match/core/storage/app_prefs.dart';
import 'package:swan_match/core/storage/pref_names.dart';
import 'package:swan_match/core/utils/utils.dart';
import 'package:swan_match/features/chat/cubit/chat_state.dart';
import 'package:swan_match/features/chat/data/chat_Repository.dart';
import 'package:swan_match/features/chat/model/message_model.dart';
import 'package:swan_match/features/matches/data/matches_repository.dart';

class ChatCubit extends Cubit<ChatState> {
  final SocketService socketService;
  final ChatRepository repository;
  final MatchRepository matchRepository;

  ChatCubit(this.socketService, this.repository, this.matchRepository)
    : super(ChatState());

  Future<void> loadMessages(String conversationId) async {
    try {
      emit(state.copyWith(isLoading: true, error: null));

      final messages = await repository.getMessages(conversationId);
      var currentUserId = AppPrefs.getString(PrefNames.userId);

      final blockStatus = await repository.canSendMessage(
        conversationId,
        currentUserId,
      );

      if (!isClosed) {
        emit(
          state.copyWith(
            messages: messages,
            isLoading: false,
            canSendMessage: !blockStatus.isBlocked,
            isBlocked: blockStatus.isBlocked,
            blockedByMe: blockStatus.blockedByMe,
          ),
        );
      }
    } catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(isLoading: false, error: "Failed to load messages"),
        );
      }
    }
  }

  void connect(String conversationId, String currentUserId) {
    socketService.connect();
    socketService.joinConversation(conversationId);

    if (!isClosed) {
      emit(state.copyWith(isConnected: true));
    }

    socketService.listenMessages((data) {
      if (isClosed) return;

      final message = MessageModel.fromJson(data);
      if (message.senderId == currentUserId) return;

      final updated = List<MessageModel>.from(state.messages)..add(message);

      emit(state.copyWith(messages: updated));
    });
  }

  void sendMessage({
    required String conversationId,
    required String senderId,
    required String message,
  }) {
    socketService.sendMessage(
      conversationId: conversationId,
      senderId: senderId,
      message: message,
    );

    final newMessage = MessageModel(
      conversationId: conversationId,
      senderId: senderId,
      message: message,
      createdAt: DateTime.now().toUtc(),
      id: '',
      seen: false,
    );

    final updated = List<MessageModel>.from(state.messages)..add(newMessage);

    if (!isClosed) {
      emit(state.copyWith(messages: updated));
    }
  }

  @override
  Future<void> close() {
    socketService.removeMessageListener();
    socketService.disconnect();
    return super.close();
  }

  Future<void> blockRequest(String matchId) async {
    try {
      await matchRepository.blockRequest(matchId);

      if (!isClosed) {
        emit(
          state.copyWith(
            isBlocked: true,
            blockedByMe: true,
            canSendMessage: false,
          ),
        );
      }
    } catch (e) {
      Utils.showError("Failed to block user");
    }
  }

  Future<void> unblockRequest(String matchId) async {
    try {
      await matchRepository.acceptRequest(matchId);

      if (!isClosed) {
        emit(
          state.copyWith(
            isBlocked: false,
            blockedByMe: false,
            canSendMessage: true,
          ),
        );
      }
    } catch (e) {
      Utils.showError("Failed to unblock user");
    }
  }
}
