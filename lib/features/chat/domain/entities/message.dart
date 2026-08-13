enum MessageStatus {
  sending,  // optimistically added, not yet confirmed by server
  sent,     // server confirmed receipt
  read,     // recipient has read it
  failed,   // send attempt failed — show retry
}

enum MessageType { text, image, file }

class Message {
  final String id;
  final String conversationId;
  final String senderId;
  final MessageType type;
  final String? content;       // text content
  final String? fileUrl;       // image or file URL
  final String? fileName;      // original filename for file type
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;
  final MessageStatus status;  // client-side only, not from API

  const Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.type,
    this.content,
    this.fileUrl,
    this.fileName,
    required this.isRead,
    this.readAt,
    required this.createdAt,
    this.status = MessageStatus.sent,
  });

  bool get isMine => false; // overridden in UI with current user id

  Message copyWith({
    String? id,
    MessageStatus? status,
    bool? isRead,
    DateTime? readAt,
    String? fileUrl,
  }) {
    return Message(
      id:             id             ?? this.id,
      conversationId: conversationId,
      senderId:       senderId,
      type:           type,
      content:        content,
      fileUrl:        fileUrl        ?? this.fileUrl,
      fileName:       fileName,
      isRead:         isRead         ?? this.isRead,
      readAt:         readAt         ?? this.readAt,
      createdAt:      createdAt,
      status:         status         ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Message && other.id == id);

  @override
  int get hashCode => id.hashCode;
}