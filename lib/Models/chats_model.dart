class ChatThreadModel {
  final String chatId;
  final String receiverId;
  final String username;
  final String avatarUrl;
  final String latestMessageContent;
  final DateTime timestamp;
  final int unreadCount;

  ChatThreadModel({
    required this.chatId,
    required this.receiverId,
    required this.username,
    required this.avatarUrl,
    required this.latestMessageContent,
    required this.timestamp,
    required this.unreadCount,
  });

  factory ChatThreadModel.fromMap(Map<String, dynamic> map) {
    return ChatThreadModel(
      chatId: map['chat_id'] ?? '',
      receiverId: map['receiver_id'] ?? '',
      username: map['username'] ?? '',
      avatarUrl: map['avatar_url'] ?? '',
      latestMessageContent: map['content'] ?? '',
      timestamp: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
      unreadCount: map['unread_count'] ?? 0,
    );
  }
}
