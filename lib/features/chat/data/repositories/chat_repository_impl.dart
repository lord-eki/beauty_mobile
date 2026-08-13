import '../datasources/chat_remote_datasource.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/i_chat_repository.dart';
import '../../../../core/errors/failures.dart';

class ChatRepositoryImpl implements IChatRepository {
  const ChatRepositoryImpl({required ChatRemoteDataSource remoteDataSource})
      : _remote = remoteDataSource;

  final ChatRemoteDataSource _remote;

  @override
  Future<({List<Conversation>? conversations, Failure? failure})>
  getConversations() async {
    final result = await _remote.getConversations();
    if (result.failure != null) return (conversations: null, failure: result.failure);
    return (
    conversations: result.conversations!.map((c) => c.toEntity()).toList(),
    failure:       null,
    );
  }

  @override
  Future<({Conversation? conversation, Failure? failure})>
  startConversation({required String businessProfileId}) async {
    final result = await _remote.startConversation(
        businessProfileId: businessProfileId);
    if (result.failure != null) return (conversation: null, failure: result.failure);
    return (conversation: result.conversation!.toEntity(), failure: null);
  }

  @override
  Future<({List<Message>? messages, Failure? failure})>
  getMessages(String conversationId) async {
    final result = await _remote.getMessages(conversationId);
    if (result.failure != null) return (messages: null, failure: result.failure);
    return (
    messages: result.messages!.map((m) => m.toEntity()).toList(),
    failure:  null,
    );
  }

  @override
  Future<({Message? message, Failure? failure})> sendMessage({
    required String conversationId,
    required String content,
    required MessageType type,
  }) async {
    final result = await _remote.sendMessage(
      conversationId: conversationId,
      content:        content,
      type:           type,
    );
    if (result.failure != null) return (message: null, failure: result.failure);
    return (message: result.message!.toEntity(), failure: null);
  }

  @override
  Future<({bool? success, Failure? failure})> markAsRead(
      String messageId) async {
    final result = await _remote.markAsRead(messageId);
    return (success: result.success, failure: result.failure);
  }

  @override
  Stream<Message> messageStream(String conversationId) =>
      _remote.messageStream(conversationId);

  @override
  void disconnectStream(String conversationId) =>
      _remote.disconnectStream(conversationId);
}