import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/chat_providers.dart';
import '../widgets/chat_widgets.dart';
import '../../domain/entities/message.dart';
import '../../../../features/auth/presentation/providers/auth_providers.dart';

class ConversationScreen extends ConsumerStatefulWidget {
  const ConversationScreen({
    super.key,
    required this.conversationId,
    required this.businessName,
  });

  final String conversationId;
  final String businessName;

  @override
  ConsumerState<ConversationScreen> createState() =>
      _ConversationScreenState();
}

class _ConversationScreenState extends ConsumerState<ConversationScreen> {
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool animated = true}) {
    if (!_scrollCtrl.hasClients) return;
    if (animated) {
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve:    Curves.easeOut,
      );
    } else {
      _scrollCtrl.jumpTo(_scrollCtrl.position.maxScrollExtent);
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatState   = ref.watch(chatNotifierProvider(widget.conversationId));
    final currentUser = ref.watch(currentUserProvider);
    final myId        = currentUser?.id ?? '';

    // Scroll to bottom when new messages arrive
    ref.listen(chatNotifierProvider(widget.conversationId), (prev, next) {
      if ((prev?.messages.length ?? 0) < next.messages.length) {
        WidgetsBinding.instance.addPostFrameCallback(
              (_) => _scrollToBottom(),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.businessName,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600)),
            Text(
              chatState.isConnected ? 'Online' : 'Connecting...',
              style: TextStyle(
                fontSize: 12,
                color: chatState.isConnected
                    ? Colors.green[600]
                    : Colors.orange[600],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // ── Reconnecting banner ───────────────────────────────────────
          ConnectionBanner(isConnected: chatState.isConnected),

          // ── Messages ─────────────────────────────────────────────────
          Expanded(
            child: chatState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : chatState.messages.isEmpty
                ? Center(
              child: Text(
                'No messages yet.\nSay hello! 👋',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant,
                ),
              ),
            )
                : ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: chatState.messages.length,
              itemBuilder: (_, i) {
                final msg  = chatState.messages[i];
                final prev = i > 0
                    ? chatState.messages[i - 1]
                    : null;

                // Show date separator when day changes
                final showDate = prev == null ||
                    prev.createdAt.day != msg.createdAt.day;

                return Column(
                  children: [
                    if (showDate)
                      DateSeparator(date: msg.createdAt),
                    MessageBubble(
                      message: msg,
                      isMe:    msg.senderId == myId,
                      onRetry: msg.status == MessageStatus.failed
                          ? () => ref
                          .read(chatNotifierProvider(
                          widget.conversationId)
                          .notifier)
                          .retry(msg.id)
                          : null,
                    ),
                  ],
                );
              },
            ),
          ),

          // ── Input bar ──────────────────────────────────────────────────
          MessageInputBar(
            enabled: !chatState.isSending,
            onSend: (text) => ref
                .read(chatNotifierProvider(widget.conversationId).notifier)
                .send(text),
          ),
        ],
      ),
    );
  }
}