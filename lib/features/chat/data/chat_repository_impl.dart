import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:swan_match/core/constants/api_constants.dart';
import 'package:swan_match/core/storage/squlite_db_storage.dart';
import 'package:swan_match/features/chat/data/chat_Repository.dart';
import 'package:swan_match/features/chat/model/chat_model.dart';
import 'package:swan_match/features/chat/model/message_model.dart';
import '../../../../core/network/api_client.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ApiClient apiClient;
  final SQLiteDbStorage sqlite = SQLiteDbStorage();

  ChatRepositoryImpl(this.apiClient);

  @override
  Future<List<ChatModel>> getChats() async {
    try {
      final response = await apiClient.get(ApiConstants.getConversationsList);

      final List data = response.data["data"];
      log(response.toString());

      return data.map((e) => ChatModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data["message"] ?? "API Error");
    }
  }

  @override
  Future<List<MessageModel>> getMessages(String conversationId) async {
    try {
      final response = await apiClient.get(
        ApiConstants.getMessages,
        queryParameters: {"conversationId": conversationId},
      );

      final List data = response.data["data"];
      log(response.toString());

      return data.map((e) => MessageModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data["message"] ?? "API Error");
    }
  }

  @override
  Future<BlockStatus> canSendMessage(
    String matchId,
    String currentUserId,
  ) async {
    final blockedInfo = await sqlite.isUserBlocked(matchId, currentUserId);

    final bool isBlocked = blockedInfo["isBlocked"];
    final String? blockedBy = blockedInfo["blockedBy"];

    final bool blockedByMe = blockedBy == currentUserId;

    return BlockStatus(isBlocked: isBlocked, blockedByMe: blockedByMe);
  }
}

class BlockStatus {
  final bool isBlocked;
  final bool blockedByMe;

  BlockStatus({required this.isBlocked, required this.blockedByMe});
}
