import '../entities/conversation.dart';
import '../entities/message.dart';
import '../../../../core/errors/failures.dart';

abstract class IChatRepository {
  /// GET /api/conversations
  Future<({List<Conversation>? conversations, bool fromCache, Failure? failure})> getConversations();

  /// POST /api/conversations  — start a new thread with a business
  Future<({Conversation? conversation, Failure? failure})>  startConversation({required String businessProfileId});

  /// GET /api/conversations/{id}/messages  (oldest first; [afterId] = only newer ones)
  Future<({List<Message>? messages, bool fromCache, Failure? failure})> getMessages(String conversationId, {String? afterId});

  /// POST /api/conversations/{id}/messages
  Future<({Message? message, Failure? failure})> sendMessage({required String conversationId, required String content,required MessageType type,});

  /// PUT /api/messages/{id}/read
  Future<({bool? success, Failure? failure})> markAsRead(String messageId);
}