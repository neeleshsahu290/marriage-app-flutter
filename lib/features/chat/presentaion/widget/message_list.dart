import 'package:flutter/material.dart';
import 'package:swan_match/features/chat/model/message_model.dart';
import 'package:swan_match/features/chat/presentaion/widget/message_bubble.dart';

class MessageList extends StatelessWidget {
  final List<MessageModel> messages;
  final ScrollController scrollController;
  final String currentUserId;

  const MessageList({
    super.key,
    required this.messages,
    required this.scrollController,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      reverse: false,
      controller: scrollController,
      padding: const EdgeInsets.symmetric(vertical: 10),
      itemCount: messages.length,
      itemBuilder: (_, index) {
        final message = messages[index];

        return MessageBubble(message: message, currentUserId: currentUserId);
      },
    );
  }
}
