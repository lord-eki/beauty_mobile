import '../../domain/entities/conversation.dart';
import '../../domain/entities/message.dart';

// ── Message model ─────────────────────────────────────────────────────────────

class MessageModel {
  final String id;
  final String conversationId;
  final String senderId;
  final String messageType;
  final String? content;
  final String? fileUrl;
  final String? fileName;
  final bool isRead;
  final String? readAt;
  final String createdAt;

  const MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.messageType,
    this.content,
    this.fileUrl,
    this.fileName,
    required this.isRead,
    this.readAt,
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> j) => MessageModel(
    id:             j['id'].toString(),
    conversationId: (j['conversation_id'] ?? '').toString(),
    senderId:       (j['sender_id'] ??
                    (j['sender'] is Map ? j['sender']['id'] : null) ??
                    '').toString(),
    messageType:    j['message_type'] as String? ?? 'text',
    content:        j['content'] as String?,
    fileUrl:        j['file_url'] as String?,
    fileName:       j['file_name'] as String?,
    isRead:         j['is_read'] as bool? ?? false,
    readAt:         j['read_at'] as String?,
    createdAt:      (j['created_at'] as String?) ?? DateTime.now().toIso8601String(),
  );

  Message toEntity() => Message(
    id:             id,
    conversationId: conversationId,
    senderId:       senderId,
    type:           _parseType(messageType),
    content:        content,
    fileUrl:        fileUrl,
    fileName:       fileName,
    isRead:         isRead,
    readAt:         readAt != null ? DateTime.tryParse(readAt!)?.toLocal() : null,
    createdAt:      DateTime.parse(createdAt).toLocal(),
    status:         MessageStatus.sent,
  );

  static MessageType _parseType(String t) => switch (t) {
    'image' => MessageType.image,
    'file'  => MessageType.file,
    _       => MessageType.text,
  };
}

// ── Conversation model ────────────────────────────────────────────────────────

class ConversationModel {
  final String id;
  final String customerId;
  final String providerId;
  final String businessProfileId;
  final String businessName;
  final String? businessImage;
  final String? customerName;
  final String? title;
  final String? avatar;
  final String status;
  final MessageModel? lastMessage;
  final int unreadCount;
  final String? lastMessageAt;

  const ConversationModel({
    required this.id,
    required this.customerId,
    required this.providerId,
    required this.businessProfileId,
    required this.businessName,
    this.businessImage,
    this.customerName,
    this.title,
    this.avatar,
    required this.status,
    this.lastMessage,
    required this.unreadCount,
    this.lastMessageAt,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> j) =>
      ConversationModel(
        id:                j['id'].toString(),
        customerId:        j['customer_id'].toString(),
        providerId:        j['provider_id'].toString(),
        businessProfileId: j['business_profile_id'].toString(),
        businessName:      j['business_name'] as String? ?? '',
        businessImage:     j['business_image'] as String?,
        customerName:      j['customer_name'] as String?,
        title:             j['title'] as String?,
        avatar:            j['avatar'] as String?,
        status:            j['status'] as String? ?? 'active',
        unreadCount:       (j['unread_count'] as num?)?.toInt() ?? 0,
        lastMessageAt:     j['last_message_at'] as String?,
        lastMessage: j['last_message'] != null
            ? MessageModel.fromJson(
            Map<String, dynamic>.from(j['last_message'] as Map))
            : null,
      );

  Conversation toEntity() => Conversation(
    id:                id,
    customerId:        customerId,
    providerId:        providerId,
    businessProfileId: businessProfileId,
    businessName:      businessName,
    businessImage:     businessImage,
    customerName:      customerName,
    title:             title,
    avatar:            avatar,
    status:            status,
    lastMessage:       lastMessage?.toEntity(),
    unreadCount:       unreadCount,
    lastMessageAt: lastMessageAt != null
        ? DateTime.tryParse(lastMessageAt!)?.toLocal()
        : null,
  );
}