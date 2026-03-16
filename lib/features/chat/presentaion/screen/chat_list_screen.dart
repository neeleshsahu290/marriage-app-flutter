import 'package:flutter/material.dart';
import 'package:swan_match/features/chat/cubit/chat_list_cubit.dart';
import 'package:swan_match/features/chat/cubit/chat_list_state.dart';
import 'package:swan_match/features/chat/presentaion/widget/chat_list_view.dart';
import 'package:swan_match/features/chat/presentaion/widget/no_chats_empty.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _ChatListView();
  }
}

class _ChatListView extends StatefulWidget {
  const _ChatListView();

  @override
  State<_ChatListView> createState() => _ChatListViewState();
}

class _ChatListViewState extends State<_ChatListView> {
  @override
  void initState() {
    context.read<ChatListCubit>().fetchChats();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatListCubit, ChatListState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.error != null) {
          return Center(child: Text(state.error!));
        }

        if (state.chats.isEmpty) {
          return const NoChatsEmptyWidget();
        }

        return ChatListView(chats: state.chats);
      },
    );
  }
}
