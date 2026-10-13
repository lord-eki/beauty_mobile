import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/chat_models.dart';
import '../../domain/entities/message.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failures.dart';


class ChatRemoteDataSource {
  ChatRemoteDataSource(
    this._dio, {
    Box<dynamic>? cacheBox,
    String? Function()? currentUserId,
  })  : _cache = cacheBox,
        _userId = currentUserId;

  final Dio _dio;
  final Box<dynamic>? _cache;
  final String? Function()? _userId;

  // ── Offline copy ────────────────────────────────────────────────────────────
  // The inbox and each conversation's recent messages are saved per user, so
  // they can still be read without a connection.

  static const _maxSavedMessages = 100;

  String? get _uid => _userId?.call();
  String? get _inboxKey => _uid == null ? null : 'chat_inbox_$_uid';
  String? _msgsKey(String conversationId) =>
      _uid == null ? null : 'chat_msgs_${_uid}_$conversationId';

  bool _isOffline(Failure f) => f is NetworkFailure || f is TimeoutFailure;

  void _put(String? key, Object value) {
    if (key == null) return;
    try {
      _cache?.put(key, jsonEncode(value));
    } catch (_) {}
  }

  List<Map<String, dynamic>>? _readList(String? key) {
    if (key == null) return null;
    try {
      final stored = _cache?.get(key);
      if (stored is! String) return null;
      return (jsonDecode(stored) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      return null;
    }
  }

  /// Adds new messages to the saved history (no duplicates, newest 100 kept).
  void _mergeMessages(String conversationId, List<Map<String, dynamic>> add) {
    final key = _msgsKey(conversationId);
    if (key == null || add.isEmpty) return;
    final merged = [...?_readList(key)];
    final ids = merged.map((m) => m['id'].toString()).toSet();
    for (final m in add) {
      if (ids.add(m['id'].toString())) merged.add(m);
    }
    _put(key, merged.length > _maxSavedMessages
        ? merged.sublist(merged.length - _maxSavedMessages)
        : merged);
  }

  /// Removes everything saved for the current user (call on logout).
  Future<void> clearCache() async {
    final box = _cache;
    if (box == null) return;
    final keys = box.keys
        .where((k) => k.toString().startsWith('chat_inbox_') ||
            k.toString().startsWith('chat_msgs_'))
        .toList();
    await box.deleteAll(keys);
  }

  Future<({List<ConversationModel>? conversations, bool fromCache, Failure? failure})>
  getConversations() async {
    try {
      final res  = await _dio.get('/conversations');
      final list = (res.data['data'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      _put(_inboxKey, list);
      return (
        conversations: list.map(ConversationModel.fromJson).toList(),
        fromCache: false,
        failure: null,
      );
    } on DioException catch (e) {
      final failure = AppException.fromDioError(e).failure;
      if (_isOffline(failure)) {
        final saved = _readList(_inboxKey);
        if (saved != null) {
          return (
            conversations: saved.map(ConversationModel.fromJson).toList(),
            fromCache: true,
            failure: null,
          );
        }
      }
      return (conversations: null, fromCache: false, failure: failure);
    } catch (e) {
      return (conversations: null, fromCache: false, failure: UnknownFailure(e.toString()));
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
  Future<({List<MessageModel>? messages, bool fromCache, Failure? failure})>
  getMessages(
    String conversationId, {
    String? afterId,
  }) async {
    try {
      final res = await _dio.get(
        '/conversations/$conversationId/messages',
        queryParameters: {'after_id': ?afterId},
      );
      final list = (res.data['data'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      if (afterId == null) {
        // Full load: this becomes the saved copy.
        _put(
          _msgsKey(conversationId),
          list.length > _maxSavedMessages
              ? list.sublist(list.length - _maxSavedMessages)
              : list,
        );
      } else {
        _mergeMessages(conversationId, list);
      }

      return (
        messages: list.map(MessageModel.fromJson).toList(),
        fromCache: false,
        failure: null,
      );
    } on DioException catch (e) {
      final failure = AppException.fromDioError(e).failure;
      if (afterId == null && _isOffline(failure)) {
        final saved = _readList(_msgsKey(conversationId));
        if (saved != null) {
          return (
            messages: saved.map(MessageModel.fromJson).toList(),
            fromCache: true,
            failure: null,
          );
        }
      }
      return (messages: null, fromCache: false, failure: failure);
    } catch (e) {
      return (messages: null, fromCache: false, failure: UnknownFailure(e.toString()));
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
      _mergeMessages(conversationId, [data]);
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