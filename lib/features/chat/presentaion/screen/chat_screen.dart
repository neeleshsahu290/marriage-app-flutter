import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:swan_match/core/storage/app_prefs.dart';
import 'package:swan_match/core/storage/pref_names.dart';
import 'package:swan_match/core/theme/app_colors.dart';
import 'package:swan_match/core/utils/extensions.dart';
import 'package:swan_match/core/utils/utils.dart';
import 'package:swan_match/features/chat/cubit/chat_cubit.dart';
import 'package:swan_match/features/chat/cubit/chat_state.dart';
import 'package:swan_match/features/chat/presentaion/widget/chat_input.dart';
import 'package:swan_match/features/chat/presentaion/widget/message_list.dart';
import 'package:swan_match/shared/widgets/my_text.dart';

class ChatScreen extends StatefulWidget {
  final String conversationId;
  final String userId;
  final String matchId;

  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.userId,
    required this.matchId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final String _currentUserId;

  @override
  void initState() {
    super.initState();
    _currentUserId = AppPrefs.getString(PrefNames.userId);
    _initializeChat(context, context.read<ChatCubit>());
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initializeChat(BuildContext context, ChatCubit cubit) async {
    try {
      final firstChatMessage = context.tr.firstChatMessage;
      cubit.connect(widget.conversationId, _currentUserId);

      await cubit.loadMessages(widget.conversationId);

      final state = cubit.state;

      if (state.error == null && state.messages.isEmpty) {
        cubit.sendMessage(
          conversationId: widget.conversationId,
          senderId: _currentUserId,
          message: firstChatMessage,
        );
      }
    } catch (e) {
      if (mounted) {
        Utils.showError("Failed to load chat. Please try again.");
      }
    }
  }

  void sendMessage(String text) {
    if (text.trim().isEmpty) return;

    context.read<ChatCubit>().sendMessage(
      conversationId: widget.conversationId,
      senderId: _currentUserId,
      message: text,
    );

    _controller.clear();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      // ignore: deprecated_member_use
      onPopInvoked: (didPop) {
        if (didPop) return;

        final state = context.read<ChatCubit>().state;

        if (state.messages.isNotEmpty) {
          final lastMessage = state.messages.last;

          context.pop({
            "lastMessage": lastMessage.message,
            "lastMessageTime": lastMessage.createdAt,
          });
        } else {
          context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.tr.chat),
          actions: [
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == "block") {
                  await context.read<ChatCubit>().blockRequest(widget.matchId);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: "block",
                  child: Text(context.tr.blockUser),
                ),
              ],
            ),
          ],
        ),

        body: BlocListener<ChatCubit, ChatState>(
          listenWhen: (previous, current) =>
              previous.messages.length != current.messages.length,
          listener: (context, state) {
            _scrollToBottom();
          },
          child: BlocBuilder<ChatCubit, ChatState>(
            builder: (context, state) {
              return Column(
                children: [
                  if (state.isLoading)
                    const LinearProgressIndicator(minHeight: 2),

                  Expanded(
                    child: MessageList(
                      messages: state.messages,
                      scrollController: _scrollController,
                      currentUserId: _currentUserId,
                    ),
                  ),

                  if (state.isBlocked)
                    _blockedWidget(state)
                  else
                    ChatInput(controller: _controller, onSend: sendMessage),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _blockedWidget(ChatState state) {
    if (state.blockedByMe) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.block, color: AppColors.primary, size: 28),

            const SizedBox(height: 8),

            MyText(
              text: context.tr.youBlockedUser,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),

            const SizedBox(height: 6),

            MyText(
              text: context.tr.unblockToChat,
              textAlignment: TextAlign.center,
              fontSize: 13,
              color: AppColors.textSecondary,
            ),

            const SizedBox(height: 14),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  context.read<ChatCubit>().unblockRequest(widget.matchId);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: MyText(
                  text: context.tr.unblockAndChat,
                  color: AppColors.textInverse,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.block, color: AppColors.textSecondary, size: 28),

          const SizedBox(height: 8),

          MyText(
            text: context.tr.cannotSendMessages,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),

          const SizedBox(height: 6),

          MyText(
            text: context.tr.userBlockedYou,
            textAlignment: TextAlign.center,
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
