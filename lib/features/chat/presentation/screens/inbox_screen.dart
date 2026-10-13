import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/chat_providers.dart';
import '../../domain/entities/conversation.dart';
import '../../../../core/router/app_router.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Pick up new messages while the inbox is open.
    Future.microtask(
        () => ref.read(conversationsProvider.notifier).refreshSilently());
    _timer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => ref.read(conversationsProvider.notifier).refreshSilently(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final conversations = ref.watch(conversationsProvider);
    final theme         = Theme.of(context);
    final scheme        = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: conversations.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Ionicons.alert_circle_outline,
                  size: 48, color: scheme.onSurfaceVariant),
              const SizedBox(height: 12),
              Text(err.toString(), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () =>
                    ref.read(conversationsProvider.notifier).refresh(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Ionicons.chatbox_ellipses_outline,
                      size: 64, color: scheme.onSurfaceVariant),
                  const SizedBox(height: 16),
                  Text('No conversations yet',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      ref.watch(isProviderUserProvider)
                          ? 'When a customer messages your business, the conversation will appear here.'
                          : 'Tap Message on any business, service or product to start chatting.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant),
                    ),
                  ),
                  if (!ref.watch(isProviderUserProvider)) ...[
                    const SizedBox(height: 16),
                    FilledButton.tonal(
                      onPressed: () => context.go(AppRoutes.home),
                      child: const Text('Browse listings'),
                    ),
                  ],
                ],
              ),
            );
          }

          final offline = ref.read(conversationsProvider.notifier).isOffline;
          return Column(children: [
            if (offline)
              Container(
                width: double.infinity,
                color: scheme.secondaryContainer,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(children: [
                  Icon(Icons.cloud_off_outlined,
                      size: 16, color: scheme.onSecondaryContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "You're offline — showing your saved conversations",
                      style: TextStyle(
                          fontSize: 12.5, color: scheme.onSecondaryContainer),
                    ),
                  ),
                ]),
              ),
            Expanded(
              child: RefreshIndicator(
            onRefresh: () =>
                ref.read(conversationsProvider.notifier).refresh(),
            child: ListView.separated(
              itemCount:       list.length,
              separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
              itemBuilder: (_, i) => _ConversationTile(
                conversation: list[i],
                onTap: () async {
                  await context.push(
                    '/inbox/${list[i].id}',
                    extra: ConversationRouteArgs(
                        businessName: list[i].displayName),
                  );
                  // Unread counts change while chatting — refresh on return.
                  if (mounted) {
                    ref.read(conversationsProvider.notifier).refreshSilently();
                  }
                },
              ),
            ),
          ),
            ),
          ]);
        },
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    required this.conversation,
    required this.onTap,
  });

  final Conversation conversation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasUnread = conversation.hasUnread;

    return ListTile(
      onTap:       onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(
        radius: 26,
        backgroundColor: scheme.primaryContainer,
        backgroundImage: (conversation.avatar ?? conversation.businessImage) != null
            ? CachedNetworkImageProvider(
                (conversation.avatar ?? conversation.businessImage)!)
            : null,
        child: (conversation.avatar ?? conversation.businessImage) == null
            ? Text(
          conversation.displayName.isNotEmpty
              ? conversation.displayName[0].toUpperCase()
              : '?',
          style: TextStyle(
              fontWeight: FontWeight.w700,
              color: scheme.onPrimaryContainer),
        )
            : null,
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              conversation.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          if (conversation.lastMessageAt != null)
            Text(
              _formatTime(conversation.lastMessageAt!),
              style: theme.textTheme.bodySmall?.copyWith(
                color: hasUnread ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight:
                hasUnread ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
        ],
      ),
      subtitle: Row(
        children: [
          Expanded(
            child: Text(
              conversation.preview,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: hasUnread
                    ? scheme.onSurface
                    : scheme.onSurfaceVariant,
                fontWeight:
                hasUnread ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ),
          if (hasUnread)
            Container(
              margin:  const EdgeInsets.only(left: 8),
              padding: const EdgeInsets.symmetric(
                  horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color:        scheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${conversation.unreadCount}',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: scheme.onPrimary),
              ),
            ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    if (dt.day == now.day && dt.month == now.month) {
      final h = dt.hour;
      final m = dt.minute.toString().padLeft(2, '0');
      final p = h < 12 ? 'AM' : 'PM';
      final h12 = h == 0 ? 12 : (h > 12 ? h - 12 : h);
      return '$h12:$m $p';
    }
    if (now.difference(dt).inDays < 7) {
      const days = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
      return days[dt.weekday - 1];
    }
    final months = ['Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${dt.day} ${months[dt.month - 1]}';
  }
}