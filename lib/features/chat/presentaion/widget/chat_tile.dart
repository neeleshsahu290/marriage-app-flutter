import 'package:cached_network_image/cached_network_image.dart';
import 'dart:developer';
import 'package:swan_match/core/utils/date_utils.dart' as d;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:swan_match/core/router/route_names.dart';
import 'package:swan_match/core/services/subscription_manager.dart';
import 'package:swan_match/features/chat/cubit/chat_list_cubit.dart';
import 'package:swan_match/features/chat/model/chat_model.dart';
import 'package:swan_match/features/subscription/presentation/widgets/show_premium_dilog.dart';

class ChatTile extends StatelessWidget {
  final ChatModel chat;

  const ChatTile({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    final name = chat.fullName ?? "Unknown";
    final lastMessage = chat.lastMessage ?? "Start conversation";

    return InkWell(
      onTap: () async {
        bool has = SubscriptionManager.I.hasActiveSubscription();
        if (!has) {
          showPremiumPaymentDialog(context);
          return;
        }
        final result = await context.push(
          RouteNames.chatItem,
          extra: {
            "conversationId": chat.conversationId,
            "userId": chat.userId,
            "matchId": chat.matchId,
          },
        );
        if (result != null && result is Map<String, dynamic>) {
          final String? lastMessage = result["lastMessage"] as String?;
          final DateTime? lastMessageTime =
              result["lastMessageTime"] as DateTime?;
          if (lastMessage is String && lastMessageTime is DateTime) {
            context.read<ChatListCubit>().updateLastMessage(
              conversationId: chat.conversationId,
              message: lastMessage,
              time: lastMessageTime,
            );
          }
          // use them safely
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            /// Profile Avatar
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.grey.shade200,
              backgroundImage: chat.profilePhoto != null
                  ? CachedNetworkImageProvider(chat.profilePhoto!)
                  : null,
              child: chat.profilePhoto == null
                  ? Text(
                      name.isNotEmpty ? name[0].toUpperCase() : "N",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.black54,
                      ),
                    )
                  : null,
            ),

            const SizedBox(width: 14),

            /// Chat Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Name + Time
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      Text(
                        chat.lastMessageTime != null
                            ? d.DateUtils.formatChatTime(chat.lastMessageTime!)
                            : "",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  /// Last Message
                  Text(
                    lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // String _formatTime(DateTime time) {
  //   log("chat_time" + time.toString());
  //   final now = DateTime.now();

  //   if (now.difference(time).inDays == 0) {
  //     return "${time.hour}:${time.minute.toString().padLeft(2, '0')}";
  //   }

  //   return "${time.day}/${time.month}";
  // }
}
