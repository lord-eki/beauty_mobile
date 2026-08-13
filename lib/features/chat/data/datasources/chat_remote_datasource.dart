import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/chat_models.dart';
import '../../domain/entities/message.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failures.dart';

/// Handles both HTTP (REST) and WebSocket calls for chat.
///
/// HOW THE WEBSOCKET WORKS:
/// Each conversation has its own channel at:
///   wss://your-api.co.ke/ws/chat/{conversationId}
///
/// When connected, the server pushes JSON whenever a new message arrives.
/// We decode it into a MessageModel and emit it on a StreamController.
/// The ChatNotifier listens to this stream and appends to its message list.
class ChatRemoteDataSource {
  ChatRemoteDataSource(this._dio, this._accessToken);

  final Dio _dio;
  final String _accessToken;

  // One WebSocket channel per conversation — keyed by conversationId
  final Map<String, WebSocketChannel>      _channels    = {};
  final Map<String, StreamController<Message>> _controllers = {};

  // ── REST calls ────────────────────────────────────────────────────────────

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
      final data = res.data['data'] as Map<String, dynamic>;
      return (conversation: ConversationModel.fromJson(data), failure: null);
    } on DioException catch (e) {
      return (conversation: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (conversation: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({List<MessageModel>? messages, Failure? failure})>
  getMessages(String conversationId) async {
    try {
      final res  = await _dio.get('/conversations/$conversationId/messages');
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
      final data = res.data['data'] as Map<String, dynamic>;
      return (message: MessageModel.fromJson(data), failure: null);
    } on DioException catch (e) {
      return (message: null, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (message: null, failure: UnknownFailure(e.toString()));
    }
  }

  Future<({bool success, Failure? failure})> markAsRead(
      String messageId) async {
    try {
      await _dio.put('/messages/$messageId/read');
      return (success: true, failure: null);
    } on DioException catch (e) {
      return (success: false, failure: AppException.fromDioError(e).failure);
    } catch (e) {
      return (success: false, failure: UnknownFailure(e.toString()));
    }
  }

  // ── WebSocket ─────────────────────────────────────────────────────────────

  /// Returns a stream of incoming messages for [conversationId].
  /// Opens a WebSocket connection if one isn't already open.
  Stream<Message> messageStream(String conversationId) {
    // Return existing stream if already connected
    if (_controllers[conversationId] != null) {
      return _controllers[conversationId]!.stream;
    }

    final controller = StreamController<Message>.broadcast();
    _controllers[conversationId] = controller;

    _connect(conversationId, controller);

    return controller.stream;
  }

  void _connect(
      String conversationId,
      StreamController<Message> controller,
      ) {
    try {
      final uri = Uri.parse(
        '${AppConstants.wsBaseUrl}/chat/$conversationId'
            '?token=$_accessToken',
      );
      final channel = WebSocketChannel.connect(uri);
      _channels[conversationId] = channel;

      channel.stream.listen(
            (raw) {
          // Server sends JSON: { "event": "message.sent", "data": {...} }
          try {
            final json = jsonDecode(raw as String) as Map<String, dynamic>;
            final event = json['event'] as String?;
            if (event == 'message.sent' || event == 'App\\Events\\MessageSent') {
              final data    = json['data'] as Map<String, dynamic>;
              final model   = MessageModel.fromJson(data);
              controller.add(model.toEntity());
            }
          } catch (_) {
            // Malformed frame — ignore silently
          }
        },
        onError: (Object err) {
          // Connection dropped — attempt reconnect after 3 seconds
          Future.delayed(const Duration(seconds: 3), () {
            if (!controller.isClosed) {
              _connect(conversationId, controller);
            }
          });
        },
        onDone: () {
          // Server closed the connection
          _channels.remove(conversationId);
        },
      );
    } catch (_) {
      // Could not open socket — reconnect after 3 seconds
      Future.delayed(const Duration(seconds: 3), () {
        if (!controller.isClosed) {
          _connect(conversationId, controller);
        }
      });
    }
  }

  void disconnectStream(String conversationId) {
    _channels[conversationId]?.sink.close();
    _channels.remove(conversationId);
    _controllers[conversationId]?.close();
    _controllers.remove(conversationId);
  }

  /// Call this when the user logs out to close all open connections.
  void disconnectAll() {
    for (final channel in _channels.values) {
      channel.sink.close();
    }
    for (final ctrl in _controllers.values) {
      ctrl.close();
    }
    _channels.clear();
    _controllers.clear();
  }
}