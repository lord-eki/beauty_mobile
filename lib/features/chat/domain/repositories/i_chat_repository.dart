import '../entities/conversation.dart';
import '../entities/message.dart';
import '../../../../core/errors/failures.dart';

abstract class IChatRepository {
  /// GET /api/conversations
  Future<({List<Conversation>? conversations, Failure? failure})>
  getConversations();

  /// POST /api/conversations  — start a new thread with a business
  Future<({Conversation? conversation, Failure? failure})>
  startConversation({required String businessProfileId});

  /// GET /api/conversations/{id}/messages
  Future<({List<Message>? messages, Failure? failure})>
  getMessages(String conversationId);

  /// POST /api/conversations/{id}/messages
  Future<({Message? message, Failure? failure})> sendMessage({
    required String conversationId,
    required String content,
    required MessageType type,
  });

  /// PUT /api/messages/{id}/read
  Future<({bool? success, Failure? failure})> markAsRead(String messageId);

  /// Stream of incoming messages from the WebSocket.
  /// Emits a [Message] each time one arrives from the server.
  Stream<Message> messageStream(String conversationId);

  /// Disconnect the WebSocket for a conversation.
  void disconnectStream(String conversationId);
}