import 'package:swan_match/features/chat/data/chat_repository_impl.dart';
import 'package:swan_match/features/chat/model/chat_model.dart';
import 'package:swan_match/features/chat/model/message_model.dart';

abstract class ChatRepository {
  Future<List<ChatModel>> getChats();

  Future<List<MessageModel>> getMessages(String conversationId);

  Future<BlockStatus> canSendMessage(String matchId, String currentUserId);
}
