class MessageModel {
  final String id;
  final String conversationId;
  final String senderId;
  final String message;
  final DateTime createdAt;
  final bool seen;

  MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.message,
    required this.createdAt,
    required this.seen,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json["id"],
      conversationId: json["conversation_id"],
      senderId: json["sender_id"],
      message: json["message"],
      createdAt: DateTime.parse(json["created_at"]),
      seen: json["seen"] ?? false,
    );
  }
}
