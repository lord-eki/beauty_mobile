import 'message.dart';

/// A chat thread between a customer and a business.
class Conversation {
  final String id;
  final String customerId;
  final String providerId;
  final String businessProfileId;
  final String businessName;
  final String? businessImage;
  final String? customerName;
  final String status; // 'active' | 'closed' | 'blocked'
  final Message? lastMessage;
  final int unreadCount;
  final DateTime? lastMessageAt;

  const Conversation({
    required this.id,
    required this.customerId,
    required this.providerId,
    required this.businessProfileId,
    required this.businessName,
    this.businessImage,
    this.customerName,
    required this.status,
    this.lastMessage,
    required this.unreadCount,
    this.lastMessageAt,
  });

  bool get hasUnread => unreadCount > 0;

  /// Preview text shown in the inbox list
  String get preview {
    if (lastMessage == null) return 'No messages yet';
    return switch (lastMessage!.type) {
      MessageType.text  => lastMessage!.content ?? '',
      MessageType.image => '📷 Photo',
      MessageType.file  => '📎 ${lastMessage!.fileName ?? 'File'}',
    };
  }

  Conversation copyWith({
    Message? lastMessage,
    int? unreadCount,
    DateTime? lastMessageAt,
    String? status,
  }) {
    return Conversation(
      id:                id,
      customerId:        customerId,
      providerId:        providerId,
      businessProfileId: businessProfileId,
      businessName:      businessName,
      businessImage:     businessImage,
      customerName:      customerName,
      status:            status         ?? this.status,
      lastMessage:       lastMessage    ?? this.lastMessage,
      unreadCount:       unreadCount    ?? this.unreadCount,
      lastMessageAt:     lastMessageAt  ?? this.lastMessageAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Conversation && other.id == id);

  @override
  int get hashCode => id.hashCode;
}