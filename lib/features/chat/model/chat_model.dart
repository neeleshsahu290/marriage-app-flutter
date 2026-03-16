class ChatModel {
  final String conversationId;
  final String matchId;
  final DateTime? startedAt;
  final String? userId;
  final String? fullName;
  final String? profilePhoto;
  final String? lastMessage;
  final DateTime? lastMessageTime;

  ChatModel({
    required this.conversationId,
    required this.matchId,
    this.startedAt,
    this.userId,
    this.fullName,
    this.profilePhoto,
    this.lastMessage,
    this.lastMessageTime,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      conversationId: json['conversation_id'] ?? '',
      matchId: json['match_id'] ?? '',
      startedAt: json['started_at'] != null
          ? DateTime.tryParse(json['started_at'])
          : null,
      userId: json['user_id'],
      fullName: json['full_name'],
      profilePhoto: json['profile_photo'],
      lastMessage: json['last_message'],
      lastMessageTime: json['last_message_time'] != null
          ? DateTime.tryParse(json['last_message_time'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'conversation_id': conversationId,
      'match_id': matchId,
      'started_at': startedAt?.toIso8601String(),
      'user_id': userId,
      'full_name': fullName,
      'profile_photo': profilePhoto,
      'last_message': lastMessage,
      'last_message_time': lastMessageTime?.toIso8601String(),
    };
  }
}
