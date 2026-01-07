class ChatContactEntity {
  final String contactId;
  final String contactName;
  final String lastMessage;
  final DateTime timestamp;
  final int unreadCount;

  ChatContactEntity({
    required this.contactId,
    required this.contactName,
    required this.lastMessage,
    required this.timestamp,
    required this.unreadCount,
  });
}
