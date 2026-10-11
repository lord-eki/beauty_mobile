import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/entities/user.dart';
import 'app_router.dart';


void handleAuthSuccess(BuildContext context, User user) {
  if (!context.mounted) return;
  final router = GoRouter.of(context);

  if (user.isProvider) {
    router.go(AppRoutes.dashboard);
    return;
  }

  if (router.canPop()) {
    router.pop(true);
    return;
  }

  final from = GoRouterState.of(context).uri.queryParameters['from'];
  final safe = from != null && from.startsWith('/') && !from.startsWith('//');
  router.go(safe ? from : AppRoutes.home);
}