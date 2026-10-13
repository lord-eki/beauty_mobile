import '../entities/conversation.dart';
import '../entities/message.dart';
import '../repositories/i_chat_repository.dart';
import '../../../../core/errors/failures.dart';

class GetConversationsUseCase {
  const GetConversationsUseCase(this._repo);
  final IChatRepository _repo;
  Future<({List<Conversation>? conversations, bool fromCache, Failure? failure})> call() =>
      _repo.getConversations();
}

class StartConversationUseCase {
  const StartConversationUseCase(this._repo);
  final IChatRepository _repo;
  Future<({Conversation? conversation, Failure? failure})> call({
    required String businessProfileId,
  }) =>
      _repo.startConversation(businessProfileId: businessProfileId);
}

class GetMessagesUseCase {
  const GetMessagesUseCase(this._repo);
  final IChatRepository _repo;
  Future<({List<Message>? messages, bool fromCache, Failure? failure})> call(
    String conversationId, {
    String? afterId,
  }) =>
      _repo.getMessages(conversationId, afterId: afterId);
}

class SendMessageUseCase {
  const SendMessageUseCase(this._repo);
  final IChatRepository _repo;
  Future<({Message? message, Failure? failure})> call({
    required String conversationId,
    required String content,
    required MessageType type,
  }) =>
      _repo.sendMessage(
        conversationId: conversationId,
        content:        content,
        type:           type,
      );
}

class MarkAsReadUseCase {
  const MarkAsReadUseCase(this._repo);
  final IChatRepository _repo;
  Future<({bool? success, Failure? failure})> call(String messageId) =>
      _repo.markAsRead(messageId);
}