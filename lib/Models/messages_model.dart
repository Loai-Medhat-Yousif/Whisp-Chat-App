class MessageModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String content;
  final DateTime timestamp;
  final bool isRead;
  final String messageStatus;
  final bool isCurrentUserSender;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.timestamp,
    required this.isRead,
    required this.messageStatus,
    required this.isCurrentUserSender,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json, String currentUserId) {
    return MessageModel(
      id: json['id'],
      senderId: json['sender_id'],
      receiverId: json['receiver_id'],
      content: json['content'],
      timestamp: DateTime.parse(json['created_at']),
      isRead: json['is_read'] ?? false,
      messageStatus: json['message_status'] ?? 'sent',
      isCurrentUserSender: json['sender_id'] == currentUserId,
    );
  }
}
