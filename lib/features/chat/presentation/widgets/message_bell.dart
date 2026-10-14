import 'package:beauty_app/core/router/app_router.dart';
import 'package:beauty_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:beauty_app/features/chat/presentation/providers/chat_providers.dart';
import 'package:beauty_app/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';
import 'package:ionicons_plus/ionicons_plus.dart';

import '../../domain/entities/conversation.dart';

class MessageBell extends ConsumerStatefulWidget {
  const MessageBell({super.key});

  @override
  ConsumerState<MessageBell> createState() => _MessageBellState();
}

class _MessageBellState extends ConsumerState<MessageBell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ripple = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 1600),
  );
  Timer? _poll;
  Timer? _stopRipple;

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(Duration(seconds: 5), (_) {
      if (ref.read(currentUserProvider) != null) {
        ref.read(conversationsProvider.notifier).refreshSilently();
      }
    });
  }

  void _pulse() {
    _ripple.repeat();
    _stopRipple?.cancel();
    _stopRipple = Timer(Duration(seconds: 6), _calm);
  }

  void _calm() {
    _stopRipple?.cancel();
    if (mounted) {
      _ripple
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    _stopRipple?.cancel();
    _ripple.dispose();
    super.dispose();
  }

  void _openTray() => showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _MessageTray(),
  );

  @override
  Widget build(BuildContext context) {
    if (ref.watch(currentUserProvider) == null) return SizedBox.shrink();

    ref.listen(unreadMessagesCountProvider, (prev, next) {
      if (next > (prev ?? 0)) _pulse();
      if (next == 0) _calm();
    });

    final count = ref.watch(unreadMessagesCountProvider);
    final color = Theme.of(context).colorScheme.primary;

    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _ripple,
            builder: (_, _) => CustomPaint(
              size: Size(48, 48),
              painter: _RipplePainter(_ripple.value, color),
            ),
          ),
          IconButton(
            onPressed: _openTray,
            icon: Badge(
              isLabelVisible: count > 0,
              label: Text(count > 99 ? '99+' : '$count'),
              child: Icon(
                count > 0
                    ? Ionicons.notifications_outline
                    : Ionicons.notifications_off_outline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RipplePainter extends CustomPainter {
  _RipplePainter(this.t, this.color);

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (t == 0) return;
    final center = size.center(Offset.zero);
    for (var i = 0; i < 3; i++) {
      final p = (t + i / 3) % 1.0;
      canvas.drawCircle(
        center,
        10 + p * 14,
        Paint()..color = color.withValues(alpha: (1 - p) * 0.35),
      );
    }
  }

  @override
  bool shouldRepaint(_RipplePainter old) => old.t != t || old.color != color;
}

class _MessageTray extends ConsumerWidget {
  const _MessageTray();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final all =
        ref.watch(conversationsProvider).value ?? const <Conversation>[];
    final unread = all.where((c) => c.hasUnread).toList();

    return SafeArea(
      child: Padding(
        padding: EdgeInsetsGeometry.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'New Messages',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8),
            if (unread.isEmpty)
              Padding(
                padding: EdgeInsetsGeometry.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'You are all caught up',
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
              )
            else
              for (final c in unread.take(5))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    child: Text(
                      c.displayName.isEmpty
                          ? '?'
                          : c.displayName[0].toUpperCase(),
                    ),
                  ),
                  title: Text(
                    c.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    c.preview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Badge(label: Text('${c.unreadCount}')),
                  onTap: () {
                    final router = GoRouter.of(context);
                    Navigator.pop(context);
                    router.push(
                      '/inbox/${c.id}',
                      extra: ConversationRouteArgs(
                        businessName: c.businessName,
                      ),
                    );
                  },
                ),

            SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  final router = GoRouter.of(context);
                  Navigator.pop(context);
                  router.go(AppRoutes.inbox);
                },
                child: Text(
                  unread.length > 5
                      ? 'View all (${unread.length})'
                      : 'Open inbox',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
