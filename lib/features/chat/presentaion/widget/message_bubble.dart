import 'package:flutter/material.dart';
import 'package:swan_match/core/utils/date_utils.dart' as d;
import 'package:swan_match/shared/widgets/my_text.dart';

import 'package:swan_match/features/chat/model/message_model.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final String currentUserId;

  const MessageBubble({
    super.key,
    required this.message,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMe = message.senderId == currentUserId;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: isMe ? Colors.pink : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            /// message text
            MyText(
              text: message.message,
              color: isMe ? Colors.white : Colors.black,
            ),

            const SizedBox(height: 4),

            /// time + seen
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                MyText(
                  text: d.DateUtils.formatChatTime(message.createdAt),
                  fontSize: 11,
                  color: isMe ? Colors.white70 : Colors.black54,
                ),

                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.seen ? Icons.done_all : Icons.done,
                    size: 14,
                    color: message.seen ? Colors.blue : Colors.white70,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
