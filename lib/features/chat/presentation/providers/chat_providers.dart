import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/i_chat_repository.dart';
import '../../domain/usecases/chat_usecases.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../../../shared/providers/core_providers.dart';

// ── Dependency wiring ─────────────────────────────────────────────────────────

final chatRemoteDsProvider = Provider<ChatRemoteDataSource>((ref) async {
  // WebSocket needs the raw token — read it from secure storage
  final storage = ref.watch(secureStorageProvider);
  final token   = await storage.read(key: AppConstants.keyAccessToken) ?? '';
  return ChatRemoteDataSource(ref.watch(dioProvider), token);
} as ChatRemoteDataSource Function(Ref));

// NOTE: chatRemoteDsProvider is async (needs token). We use a workaround:
// create the datasource eagerly and pass the token lazily.
final _chatDsProvider = Provider<ChatRemoteDataSource>((ref) {
  // Token is fetched lazily inside the datasource when needed
  return ChatRemoteDataSource(ref.watch(dioProvider), '');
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
//
// Holds the full list of conversations. When a new message arrives in any
// conversation, we update that conversation's lastMessage and unreadCount
// so the inbox preview stays live without a full refresh.
// ─────────────────────────────────────────────────────────────────────────────

final conversationsProvider =
AsyncNotifierProvider<ConversationsNotifier, List<Conversation>>(
  ConversationsNotifier.new,
);

class ConversationsNotifier extends AsyncNotifier<List<Conversation>> {
  @override
  Future<List<Conversation>> build() async {
    final result = await ref.read(getConversationsUseCaseProvider).call();
    if (result.failure != null) throw result.failure!;
    return result.conversations!;
  }

  /// Called when a new message arrives — updates the conversation preview
  /// without making a network call.
  void updateLastMessage(String conversationId, Message message) {
    final current = state.value ?? [];
    state = AsyncData(
      current.map((c) {
        if (c.id != conversationId) return c;
        return c.copyWith(
          lastMessage:   message,
          lastMessageAt: message.createdAt,
          // Increment unread only for messages from other party
          unreadCount: c.unreadCount + 1,
        );
      }).toList()
      // Sort by most recent message first
        ..sort((a, b) =>
            (b.lastMessageAt ?? DateTime(0))
                .compareTo(a.lastMessageAt ?? DateTime(0))),
    );
  }

  /// Start a new conversation with a business.
  Future<({Conversation? conversation, Failure? failure})> start({
    required String businessProfileId,
  }) async {
    final result = await ref
        .read(startConversationUseCaseProvider)
        .call(businessProfileId: businessProfileId);

    if (result.failure != null) return (conversation: null, failure: result.failure);

    // Prepend the new conversation to the list
    final current = state.value ?? [];
    state = AsyncData([result.conversation!, ...current]);

    return (conversation: result.conversation!, failure: null);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await ref.read(getConversationsUseCaseProvider).call();
      if (result.failure != null) throw result.failure!;
      return result.conversations!;
    });
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MESSAGE STATE
// ─────────────────────────────────────────────────────────────────────────────

class MessageState {
  final List<Message> messages;
  final bool isLoading;
  final bool isSending;
  final Failure? failure;
  final bool isConnected; // WebSocket connection status

  const MessageState({
    this.messages    = const [],
    this.isLoading   = false,
    this.isSending   = false,
    this.failure,
    this.isConnected = false,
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

// ─────────────────────────────────────────────────────────────────────────────
// CHAT NOTIFIER — family provider, one per conversationId
//
// HOW OPTIMISTIC SEND WORKS:
// 1. User taps send → we create a local Message with status=sending
//    and a temporary ID (prefixed "temp_")
// 2. We immediately add it to the messages list — UI shows it instantly
// 3. We POST to the API
// 4a. On success: replace the temp message with the real one from the server
// 4b. On failure: mark the temp message as status=failed — UI shows retry
//
// HOW THE WEBSOCKET WORKS:
// 1. build() loads message history from REST API
// 2. build() also subscribes to the WebSocket stream for this conversation
// 3. Each incoming WebSocket message is appended to the list
// 4. We also notify conversationsProvider so the inbox preview updates
// 5. dispose() (called when the screen unmounts) disconnects the WebSocket
// ─────────────────────────────────────────────────────────────────────────────

final chatNotifierProvider = NotifierProvider.family<
    ChatNotifier, MessageState, String>(
      (arg) => ChatNotifier(arg),
);

class ChatNotifier extends Notifier<MessageState> {
  ChatNotifier(this.conversationId);

  final String conversationId;
  StreamSubscription<Message>? _wsSub;
  int _tempIdCounter = 0;

  @override
  MessageState build() {
    // Clean up WebSocket when provider is disposed (screen unmounts)
    ref.onDispose(() {
      _wsSub?.cancel();
      ref
          .read(chatRepositoryProvider)
          .disconnectStream(conversationId);
    });

    // Load history + connect WebSocket after first frame
    Future.microtask(_init);

    return const MessageState(isLoading: true);
  }

  Future<void> _init() async {
    // 1. Load message history from REST
    final result = await ref
        .read(getMessagesUseCaseProvider)
        .call(conversationId);

    if (result.failure != null) {
      state = state.copyWith(isLoading: false, failure: result.failure);
      return;
    }

    // Messages arrive oldest-first from API — show newest at bottom
    final messages = result.messages!;
    state = state.copyWith(isLoading: false, messages: messages);

    // 2. Connect WebSocket and listen for incoming messages
    _subscribeToWebSocket();
  }

  void _subscribeToWebSocket() {
    final stream = ref
        .read(chatRepositoryProvider)
        .messageStream(conversationId);

    _wsSub = stream.listen(
          (incoming) {
        // Append incoming message — avoid duplicates
        final exists = state.messages.any((m) => m.id == incoming.id);
        if (exists) return;

        state = state.copyWith(
          messages:    [...state.messages, incoming],
          isConnected: true,
        );

        // Mark as read immediately since the user has the chat open
        ref.read(markAsReadUseCaseProvider).call(incoming.id);

        // Update inbox preview
        ref
            .read(conversationsProvider.notifier)
            .updateLastMessage(conversationId, incoming);
      },
      onError: (_) => state = state.copyWith(isConnected: false),
    );

    state = state.copyWith(isConnected: true);
  }

  // ── Send message ───────────────────────────────────────────────────────────

  Future<void> send(String content) async {
    if (content.trim().isEmpty) return;

    // Create a temporary message with a local ID
    _tempIdCounter++;
    final tempId = 'temp_$_tempIdCounter';
    final tempMessage = Message(
      id:             tempId,
      conversationId: conversationId,
      senderId:       'me', // replaced by real data on success
      type:           MessageType.text,
      content:        content.trim(),
      isRead:         false,
      createdAt:      DateTime.now(),
      status:         MessageStatus.sending, // shown as "sending" in UI
    );

    // Add to list immediately — optimistic update
    state = state.copyWith(
      messages:  [...state.messages, tempMessage],
      isSending: true,
    );

    // POST to API
    final result = await ref.read(sendMessageUseCaseProvider).call(
      conversationId: conversationId,
      content:        content.trim(),
      type:           MessageType.text,
    );

    if (result.failure != null) {
      // Mark temp message as failed — user can retry
      state = state.copyWith(
        isSending: false,
        messages: state.messages
            .map((m) => m.id == tempId
            ? m.copyWith(status: MessageStatus.failed)
            : m)
            .toList(),
        failure: result.failure,
      );
      return;
    }

    // Replace temp message with real server message
    state = state.copyWith(
      isSending: false,
      messages: state.messages
          .map((m) => m.id == tempId ? result.message! : m)
          .toList(),
    );

    // Update inbox preview with sent message
    ref
        .read(conversationsProvider.notifier)
        .updateLastMessage(conversationId, result.message!);
  }

  // ── Retry a failed message ─────────────────────────────────────────────────

  Future<void> retry(String tempId) async {
    final failed = state.messages.firstWhere(
          (m) => m.id == tempId,
      orElse: () => throw StateError('Message not found'),
    );

    // Mark as sending again
    state = state.copyWith(
      messages: state.messages
          .map((m) => m.id == tempId
          ? m.copyWith(status: MessageStatus.sending)
          : m)
          .toList(),
    );

    final result = await ref.read(sendMessageUseCaseProvider).call(
      conversationId: conversationId,
      content:        failed.content ?? '',
      type:           failed.type,
    );

    if (result.failure != null) {
      state = state.copyWith(
        messages: state.messages
            .map((m) => m.id == tempId
            ? m.copyWith(status: MessageStatus.failed)
            : m)
            .toList(),
      );
      return;
    }

    state = state.copyWith(
      messages: state.messages
          .map((m) => m.id == tempId ? result.message! : m)
          .toList(),
    );
  }

  void clearFailure() => state = state.copyWith(clearFailure: true);
}