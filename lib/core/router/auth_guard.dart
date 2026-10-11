import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_providers.dart';
import 'app_router.dart';

extension AuthGuard on WidgetRef {

  Future<void> requireAuth(BuildContext context, VoidCallback action) async {
    if (read(isAuthenticatedProvider)) {
      action();
      return;
    }
    final from = GoRouterState.of(context).uri.toString();
    final signedIn = await context
        .push<bool>('${AppRoutes.login}?from=${Uri.encodeComponent(from)}');

    if (signedIn == true && context.mounted && read(isAuthenticatedProvider)) {
      action();
    }
  }
}