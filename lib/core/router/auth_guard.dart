import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_providers.dart';
import 'app_router.dart';

extension AuthGuard on WidgetRef {

  void requireAuth(BuildContext context, VoidCallback action) {
    if (read(isAuthenticatedProvider)) {
      action();
      return;
    }
    final from = GoRouterState.of(context).uri.toString();
    context.push('${AppRoutes.login}?from=${Uri.encodeComponent(from)}');
  }
}