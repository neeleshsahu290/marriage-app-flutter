import 'package:flutter/material.dart';
import 'package:swan_match/features/chat/model/chat_model.dart';
import 'package:swan_match/features/chat/presentaion/widget/chat_tile.dart';

class ChatListView extends StatelessWidget {
  final List<ChatModel> chats;

  const ChatListView({super.key, required this.chats});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      itemCount: chats.length,
      separatorBuilder: (_, __) => const Divider(indent: 80, height: 1),
      itemBuilder: (context, index) {
        return ChatTile(chat: chats[index]);
      },
    );
  }
}
