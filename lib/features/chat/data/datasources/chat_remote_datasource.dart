import 'package:dio/dio.dart';
import '../models/chat_models.dart';
import '../../domain/entities/message.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failures.dart';


class ChatRemoteDataSource {
  const ChatRemoteDataSource(this._dio);

  final Dio _dio;

  Future<({List<ConversationModel>? conversations, Failure? failure})>
  getConversations() async {
    try {
      final res  = await _dio.get('/conversations');
      final list = res.data['data'] as List;
      return (
        conversations: list
            .map((e) => ConversationModel.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ))
            .toList(),
        failure: null,
      );
    } on DioException catch (e) {
      return (conversations: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (conversations: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({ConversationModel? conversation, Failure? failure})>
  startConversation({required String businessProfileId}) async {
    try {
      final res  = await _dio.post('/conversations',
          data: {'business_profile_id': businessProfileId});
      final data = Map<String, dynamic>.from(res.data['data'] as Map);
      return (conversation: ConversationModel.fromJson(data), failure: null);
    } on DioException catch (e) {
      return (conversation: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (conversation: null, failure: UnknownFailure(e.toString()));
    }
  }

  /// Oldest-first. With [afterId] only messages newer than that id are returned.
  Future<({List<MessageModel>? messages, Failure? failure})> getMessages(
    String conversationId, {
    String? afterId,
  }) async {
    try {
      final res = await _dio.get(
        '/conversations/$conversationId/messages',
        queryParameters: {'after_id': ?afterId},
      );
      final list = res.data['data'] as List;
      return (
        messages: list
            .map((e) => MessageModel.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ))
            .toList(),
        failure: null,
      );
    } on DioException catch (e) {
      return (messages: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (messages: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({MessageModel? message, Failure? failure})> sendMessage({
    required String conversationId,
    required String content,
    required MessageType type,
  }) async {
    try {
      final typeStr = switch (type) {
        MessageType.image => 'image',
        MessageType.file  => 'file',
        _                 => 'text',
      };
      final res  = await _dio.post(
        '/conversations/$conversationId/messages',
        data: {'content': content, 'message_type': typeStr},
      );
      final data = Map<String, dynamic>.from(res.data['data'] as Map);
      return (message: MessageModel.fromJson(data), failure: null);
    } on DioException catch (e) {
      return (message: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (message: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({bool success, Failure? failure})> markAsRead(String messageId) async {
    try {
      await _dio.put('/messages/$messageId/read');
      return (success: true, failure: null);
    } on DioException catch (e) {
      return (success: false, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (success: false, failure: UnknownFailure(e.toString()));
    }
  }
}