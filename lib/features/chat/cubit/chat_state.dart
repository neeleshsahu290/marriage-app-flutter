import 'package:swan_match/features/chat/model/message_model.dart';

class ChatState {
  final List<MessageModel> messages;
  final bool isConnected;
  final bool isLoading;
  final String? error;

  final bool canSendMessage;
  final bool isBlocked;
  final bool blockedByMe;

  ChatState({
    this.messages = const [],
    this.isConnected = false,
    this.isLoading = false,
    this.error,
    this.canSendMessage = true,
    this.isBlocked = false,
    this.blockedByMe = false,
  });

  ChatState copyWith({
    List<MessageModel>? messages,
    bool? isConnected,
    bool? isLoading,
    String? error,
    bool? canSendMessage,
    bool? isBlocked,
    bool? blockedByMe,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isConnected: isConnected ?? this.isConnected,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      canSendMessage: canSendMessage ?? this.canSendMessage,
      isBlocked: isBlocked ?? this.isBlocked,
      blockedByMe: blockedByMe ?? this.blockedByMe,
    );
  }
}
