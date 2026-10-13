import 'package:flutter/material.dart';
import '../../domain/entities/message.dart';

// ── Message bubble ────────────────────────────────────────────────────────────

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.onRetry,
  });

  final Message message;
  final bool isMe;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isFailed  = message.status == MessageStatus.failed;
    final isSending = message.status == MessageStatus.sending;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          top:    4,
          bottom: 4,
          left:   isMe ? 64 : 16,
          right:  isMe ? 16 : 64,
        ),
        child: Column(
          crossAxisAlignment:
          isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isMe
                    ? (isFailed
                    ? scheme.errorContainer
                    : scheme.primary)
                    : scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.only(
                  topLeft:     const Radius.circular(18),
                  topRight:    const Radius.circular(18),
                  bottomLeft:  Radius.circular(isMe ? 18 : 4),
                  bottomRight: Radius.circular(isMe ? 4  : 18),
                ),
              ),
              child: switch (message.type) {
                MessageType.text => Text(
                  message.content ?? '',
                  style: TextStyle(
                    color: isMe
                        ? (isFailed
                        ? scheme.onErrorContainer
                        : scheme.onPrimary)
                        : scheme.onSurface,
                    fontSize: 15,
                  ),
                ),
                MessageType.image => Column(
                  children: [
                    const Icon(Icons.image_outlined),
                    if (message.fileUrl != null)
                      Text(message.fileUrl!,
                          style: const TextStyle(fontSize: 12)),
                  ],
                ),
                MessageType.file => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.attach_file, size: 18),
                    const SizedBox(width: 6),
                    Text(message.fileName ?? 'File',
                        style: const TextStyle(fontSize: 14)),
                  ],
                ),
              },
            ),

            // ── Status row ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.only(top: 3, left: 4, right: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatTime(message.createdAt),
                    style: TextStyle(
                      fontSize: 11,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (isMe) ...[
                    const SizedBox(width: 4),
                    if (isSending)
                      SizedBox(
                        width: 10,
                        height: 10,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          color: scheme.onSurfaceVariant,
                        ),
                      )
                    else if (isFailed)
                      GestureDetector(
                        onTap: onRetry,
                        child: Icon(Icons.refresh,
                            size: 14, color: scheme.error),
                      )
                    else if (message.isRead)
                        Icon(Icons.done_all,
                            size: 14, color: scheme.primary)
                      else
                        Icon(Icons.done,
                            size: 14, color: scheme.onSurfaceVariant),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = h < 12 ? 'AM' : 'PM';
    final h12 = h == 0 ? 12 : (h > 12 ? h - 12 : h);
    return '$h12:$m $period';
  }
}

// ── Message input bar ─────────────────────────────────────────────────────────

class MessageInputBar extends StatefulWidget {
  const MessageInputBar({
    super.key,
    required this.onSend,
    this.enabled = true,
  });

  final void Function(String text) onSend;
  final bool enabled;

  @override
  State<MessageInputBar> createState() => _MessageInputBarState();
}

class _MessageInputBarState extends State<MessageInputBar> {
  final _ctrl = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() {
      final has = _ctrl.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _send() {
    if (!_hasText || !widget.enabled) return;
    widget.onSend(_ctrl.text.trim());
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                enabled:    widget.enabled,
                maxLines:   4,
                minLines:   1,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText:    'Type a message...',
                  filled:      true,
                  fillColor:   scheme.surfaceContainerHighest,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide:   BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                ),
              ),
            ),
            const SizedBox(width: 8),
            AnimatedScale(
              scale:    _hasText ? 1.0 : 0.8,
              duration: const Duration(milliseconds: 150),
              child: FloatingActionButton.small(
                onPressed: _hasText ? _send : null,
                backgroundColor: _hasText ? scheme.primary : scheme.surfaceContainerHighest,
                elevation: 0,
                child: Icon(
                  Icons.send_rounded,
                  color: _hasText ? scheme.onPrimary : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Date separator ────────────────────────────────────────────────────────────

class DateSeparator extends StatelessWidget {
  const DateSeparator({super.key, required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final now      = DateTime.now();
    final isToday  = date.day == now.day && date.month == now.month;
    final isYest   = date.difference(now).inDays == -1;
    final months   = ['Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'];
    final label    = isToday
        ? 'Today'
        : isYest
        ? 'Yesterday'
        : '${date.day} ${months[date.month - 1]}';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const Expanded(child: Divider()),
      ]),
    );
  }
}

// ── Connection status banner ──────────────────────────────────────────────────

class ConnectionBanner extends StatelessWidget {
  const ConnectionBanner({super.key, required this.isConnected});
  final bool isConnected;

  @override
  Widget build(BuildContext context) {
    if (isConnected) return const SizedBox.shrink();
    return Container(
      width:   double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 6),
      color:   Colors.orange[700],
      child: const Text(
        'No connection — showing saved messages, retrying…',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }
}