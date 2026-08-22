import 'package:flutter/material.dart';
import '../../../../core/errors/failures.dart';

/// Smart error widget that shows different UI based on the failure type.
/// — 402 SubscriptionRequired → shows subscribe CTA, not a generic error
/// — 404 Not Found → shows "coming soon" placeholder
/// — Everything else → shows retry button
class DashboardErrorWidget extends StatelessWidget {
  const DashboardErrorWidget({
    super.key,
    required this.error,
    this.onRetry,
    this.onSubscribe,
  });

  final Object error;
  final VoidCallback? onRetry;
  final VoidCallback? onSubscribe;

  @override
  Widget build(BuildContext context) {
    final failure = error is Failure
        ? error as Failure
        : UnknownFailure(error.toString());

    return switch (failure) {
      SubscriptionRequiredFailure() => _SubscriptionWall(
        onSubscribe: onSubscribe,
      ),
      NotFoundFailure() => _ComingSoon(),
      _ => _GenericError(
        message: failure.message,
        onRetry: onRetry,
      ),
    };
  }
}

// ── 402 — subscription wall ───────────────────────────────────────────────────

class _SubscriptionWall extends StatelessWidget {
  const _SubscriptionWall({this.onSubscribe});
  final VoidCallback? onSubscribe;

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width:  72,
              height: 72,
              decoration: BoxDecoration(
                color:        scheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(Icons.workspace_premium_outlined,
                  size: 36, color: scheme.primary),
            ),
            const SizedBox(height: 20),
            Text(
              'Subscription required',
              style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Text(
              'Activate your subscription to unlock appointments, '
                  'orders, analytics and more.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Text(
              'KSh 479 / month',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onSubscribe,
                icon:  const Icon(Icons.star_outlined),
                label: const Text('Activate subscription'),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Pay securely via M-Pesa',
              style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 404 — coming soon ─────────────────────────────────────────────────────────

class _ComingSoon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.construction_outlined,
                size: 56, color: scheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text('Coming soon',
                style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              'This feature is being set up on the server. '
                  'Check back shortly.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Generic error ─────────────────────────────────────────────────────────────

class _GenericError extends StatelessWidget {
  const _GenericError({required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded,
                size: 56, color: scheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text('Something went wrong',
                style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon:  const Icon(Icons.refresh),
                label: const Text('Try again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}