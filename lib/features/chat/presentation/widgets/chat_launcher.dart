import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/router/auth_guard.dart';
import '../providers/chat_providers.dart';

Future<void> messageBusiness(
  BuildContext context,
  WidgetRef ref, {
  required String businessId,
  required String businessName,
}) {
  return ref.requireAuth(context, () async {
    final result = await ref
        .read(conversationsProvider.notifier)
        .start(businessProfileId: businessId);

    if (!context.mounted) return;

    if (result.failure != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.failure!.message)));
      return;
    }

    AppRoutes.goToConversation(
      context,
      conversationId: result.conversation!.id,
      businessName: businessName,
    );
  });
}
