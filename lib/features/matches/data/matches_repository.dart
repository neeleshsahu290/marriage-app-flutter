import 'package:swan_match/features/chat/model/chat_model.dart';
import 'package:swan_match/shared/models/user.dart';

abstract class MatchRepository {
  Future<List<User>> getMatches(String status);

  Future<void> acceptRequest(String matchId);
  Future<void> rejectRequest(String matchId);
  Future<void> revokeRequest(String matchId);
  Future<void> passRequest(String matchId);
  Future<void> cancelRequest(String matchId);
  Future<void> blockRequest(String matchId);
  Future<ChatModel> createChat(String matchId, String userId);
}
