import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/i_chat_repository.dart';
import '../../domain/usecases/chat_usecases.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../../../shared/providers/core_providers.dart';

// ── Dependency wiring ─────────────────────────────────────────────────────────

final _chatDsProvider = Provider<ChatRemoteDataSource>((ref) {
  return ChatRemoteDataSource(
    ref.watch(dioProvider),
    // Saved inbox / message history for reading offline (per user)
    cacheBox: Hive.box(AppConstants.hiveBoxChatQueue),
    currentUserId: () => ref.read(currentUserProvider)?.id,
  );
});

final chatRepositoryProvider = Provider<IChatRepository>((ref) {
  return ChatRepositoryImpl(remoteDataSource: ref.watch(_chatDsProvider));
});

final getConversationsUseCaseProvider = Provider<GetConversationsUseCase>(
      (ref) => GetConversationsUseCase(ref.watch(chatRepositoryProvider)),
);
final startConversationUseCaseProvider = Provider<StartConversationUseCase>(
      (ref) => StartConversationUseCase(ref.watch(chatRepositoryProvider)),
);
final getMessagesUseCaseProvider = Provider<GetMessagesUseCase>(
      (ref) => GetMessagesUseCase(ref.watch(chatRepositoryProvider)),
);
final sendMessageUseCaseProvider = Provider<SendMessageUseCase>(
      (ref) => SendMessageUseCase(ref.watch(chatRepositoryProvider)),
);
final markAsReadUseCaseProvider = Provider<MarkAsReadUseCase>(
      (ref) => MarkAsReadUseCase(ref.watch(chatRepositoryProvider)),
);

// ─────────────────────────────────────────────────────────────────────────────
// CONVERSATIONS (inbox)
// ─────────────────────────────────────────────────────────────────────────────

final conversationsProvider =
AsyncNotifierProvider<ConversationsNotifier, List<Conversation>>(
  ConversationsNotifier.new,
);

class ConversationsNotifier extends AsyncNotifier<List<Conversation>> {
  bool _offline = false;

  /// True when the list on screen is the saved copy (no connection).
  bool get isOffline => _offline;

  @override
  Future<List<Conversation>> build() {
    // Signing out wipes the saved chats from this device.
    ref.listen(currentUserProvider, (prev, next) {
      if (prev != null && next == null) {
        ref.read(_chatDsProvider).clearCache();
      }
    });
    return _load();
  }

  Future<List<Conversation>> _load() async {
    final result = await ref.read(getConversationsUseCaseProvider).call();
    if (result.failure != null) throw result.failure!;
    _offline = result.fromCache;
    return result.conversations!;
  }

  /// Called from an OPEN chat when a message is sent or arrives: updates the
  /// preview, and the unread count is zero because the user is looking at it.
  void updateLastMessage(String conversationId, Message message) {
    final current = state.value ?? [];
    state = AsyncData(
      current.map((c) {
        if (c.id != conversationId) return c;
        return c.copyWith(
          lastMessage:   message,
          lastMessageAt: message.createdAt,
          unreadCount:   0,
        );
      }).toList()
        ..sort((a, b) => (b.lastMessageAt ?? DateTime(0))
            .compareTo(a.lastMessageAt ?? DateTime(0))),
    );
  }

  /// Start (or reopen) a conversation with a business.
  Future<({Conversation? conversation, Failure? failure})> start({
    required String businessProfileId,
  }) async {
    final result = await ref
        .read(startConversationUseCaseProvider)
        .call(businessProfileId: businessProfileId);

    if (result.failure != null) {
      return (conversation: null, failure: result.failure);
    }

    // The server returns the existing thread if there is one — don't duplicate it.
    final current = (state.value ?? [])
        .where((c) => c.id != result.conversation!.id)
        .toList();
    state = AsyncData([result.conversation!, ...current]);

    return (conversation: result.conversation!, failure: null);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  /// Refresh without flashing a spinner .
  Future<void> refreshSilently() async {
    final next = await AsyncValue.guard(_load);
    if (next.hasValue) state = next;
  }
}


class MessageState {
  final List<Message> messages;
  final bool isLoading;
  final bool isSending;
  final Failure? failure;
  final bool isConnected; 

  const MessageState({
    this.messages    = const [],
    this.isLoading   = false,
    this.isSending   = false,
    this.failure,
    this.isConnected = true,
  });

  MessageState copyWith({
    List<Message>? messages,
    bool? isLoading,
    bool? isSending,
    Failure? failure,
    bool? isConnected,
    bool clearFailure = false,
  }) {
    return MessageState(
      messages:    messages    ?? this.messages,
      isLoading:   isLoading   ?? this.isLoading,
      isSending:   isSending   ?? this.isSending,
      failure:     clearFailure ? null : (failure ?? this.failure),
      isConnected: isConnected ?? this.isConnected,
    );
  }
}


final chatNotifierProvider = NotifierProvider.autoDispose
    .family<ChatNotifier, MessageState, String>(
      (arg) => ChatNotifier(arg),
);

class ChatNotifier extends Notifier<MessageState> {
  ChatNotifier(this.conversationId);

  static const _pollEvery = Duration(seconds: 3);

  final String conversationId;
  Timer? _timer;
  bool _polling = false;
  int _tempIdCounter = 0;

  @override
  MessageState build() {
    ref.onDispose(() => _timer?.cancel());
    Future.microtask(_init);
    return const MessageState(isLoading: true);
  }

  Future<void> _init() async {
    await _poll(initial: true);
    // Keep polling even if the first load failed — it recovers on its own.
    _timer = Timer.periodic(_pollEvery, (_) => _poll());
  }

  String? get _lastServerId {
    for (var i = state.messages.length - 1; i >= 0; i--) {
      final id = state.messages[i].id;
      if (!id.startsWith('temp_')) return id;
    }
    return null;
  }

  Future<void> _poll({bool initial = false}) async {
    if (_polling) return;
    _polling = true;
    try {
      final afterId = initial ? null : _lastServerId;
      final result = await ref
          .read(getMessagesUseCaseProvider)
          .call(conversationId, afterId: afterId);

      if (result.failure != null) {
        state = state.copyWith(
          isLoading:   false,
          isConnected: false,
          failure: state.messages.isEmpty ? result.failure : null,
        );
        return;
      }

      final incoming = result.messages!;

      // First load, or a recovery after a failed first load: replace the list.
      if (afterId == null) {
        state = state.copyWith(
          isLoading:   false,
          isConnected: !result.fromCache,
          messages:    incoming,
          clearFailure: true,
        );
        return;
      }

      state = state.copyWith(isConnected: true, isLoading: false);
      if (incoming.isEmpty) return;

      final known = state.messages.map((m) => m.id).toSet();
      final fresh = incoming.where((m) => !known.contains(m.id)).toList();
      if (fresh.isEmpty) return;

      state = state.copyWith(messages: [...state.messages, ...fresh]);
      ref
          .read(conversationsProvider.notifier)
          .updateLastMessage(conversationId, fresh.last);
    } finally {
      _polling = false;
    }
  }

  // ── Send message ───────────────────────────────────────────────────────────

  Future<void> send(String content) async {
    if (content.trim().isEmpty) return;

    _tempIdCounter++;
    final tempId = 'temp_$_tempIdCounter';
    final myId   = ref.read(currentUserProvider)?.id ?? 'me';

    final tempMessage = Message(
      id:             tempId,
      conversationId: conversationId,
      senderId:       myId,
      type:           MessageType.text,
      content:        content.trim(),
      isRead:         false,
      createdAt:      DateTime.now(),
      status:         MessageStatus.sending,
    );

    state = state.copyWith(
      messages:  [...state.messages, tempMessage],
      isSending: true,
    );

    await _deliver(tempId, content.trim(), MessageType.text);
    state = state.copyWith(isSending: false);
  }

  Future<void> retry(String tempId) async {
    final failed = state.messages.firstWhere(
          (m) => m.id == tempId,
      orElse: () => throw StateError('Message not found'),
    );

    state = state.copyWith(
      messages: state.messages
          .map((m) => m.id == tempId ? m.copyWith(status: MessageStatus.sending) : m)
          .toList(),
    );

    await _deliver(tempId, failed.content ?? '', failed.type);
  }

  Future<void> _deliver(String tempId, String content, MessageType type) async {
    final result = await ref.read(sendMessageUseCaseProvider).call(
      conversationId: conversationId,
      content:        content,
      type:           type,
    );

    if (result.failure != null) {
      state = state.copyWith(
        messages: state.messages
            .map((m) => m.id == tempId ? m.copyWith(status: MessageStatus.failed) : m)
            .toList(),
        failure: result.failure,
      );
      return;
    }

    final real = result.message!;
    // A poll may already have delivered the real message — don't show it twice.
    final alreadyThere = state.messages.any((m) => m.id == real.id);
    state = state.copyWith(
      messages: alreadyThere
          ? state.messages.where((m) => m.id != tempId).toList()
          : state.messages.map((m) => m.id == tempId ? real : m).toList(),
      isConnected: true,
    );

    ref.read(conversationsProvider.notifier).updateLastMessage(conversationId, real);
  }

  void clearFailure() => state = state.copyWith(clearFailure: true);
}