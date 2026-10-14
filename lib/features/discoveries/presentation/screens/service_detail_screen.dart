import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/router/auth_guard.dart';
import '../../../../shared/widgets/bullet_description.dart';
import '../../../../shared/widgets/image_gallery.dart';
import '../../domain/entities/listing.dart';
import '../../../chat/presentation/widgets/chat_launcher.dart';
import '../providers/discovery_providers.dart';
import '../widgets/discovery_widgets.dart';
import 'package:ionicons_plus/ionicons_plus.dart';

class ServiceDetailScreen extends ConsumerWidget {
  const ServiceDetailScreen({super.key, required this.serviceId});

  final String serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(serviceDetailProvider(serviceId));
    final service = async.value;

    return Scaffold(
      appBar: service == null ? AppBar() : null,
      body: async.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(16),
          child: ShimmerCard(height: 320),
        ),
        error: (err, _) => ErrorRetryWidget(
          message: err is Failure ? err.message : 'Could not load this service',
          onRetry: () => ref.invalidate(serviceDetailProvider(serviceId)),
        ),
        data: (s) => _Content(service: s),
      ),
      bottomNavigationBar: service == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: SizedBox(
                  height: 50,
                  child: Row(
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 50),
                        ),
                        onPressed: service.businessId == null
                            ? null
                            : () => messageBusiness(
                                context,
                                ref,
                                businessId: service.businessId!,
                                businessName:
                                    service.businessName ?? 'Business',
                              ),
                        icon: const Icon(
                          Ionicons.chatbox_ellipses_outline,
                          size: 18,
                        ),
                        label: const Text('Message'),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: service.businessId == null
                              ? null
                              : () => _book(context, ref, service),
                          child: Text('Book now · ${service.priceLabel}'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  void _book(BuildContext context, WidgetRef ref, Listing s) {
    // Guests are sent to sign in, then returned to this page.
    ref.requireAuth(context, () {
      AppRoutes.goToAvailability(
        context,
        serviceId: s.id,
        businessId: s.businessId!,
        serviceName: s.title,
        businessName: s.businessName ?? '',
        servicePrice: s.priceMin,
        durationMinutes: s.durationMinutes,
      );
    });
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.service});

  final Listing service;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = service;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 340,
          flexibleSpace: FlexibleSpaceBar(
            background: ImageGallery(
              images: s.images,
              placeholderIcon: Icons.spa_outlined,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (s.categoryName != null)
                      _Pill(label: s.categoryName!, color: scheme.primary),
                    if (s.durationMinutes != null)
                      _Pill(
                        label: '${s.durationMinutes} min',
                        color: scheme.secondary,
                      ),
                    if (s.isHomeService)
                      _Pill(label: 'Home service', color: Colors.teal),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  s.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.priceLabel,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (descriptionBullets(s.description).isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    "What's included",
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  BulletDescription(text: s.description),
                ],

                // ── Where & when ─────────────────────────────────────────────
                if (s.locations.isNotEmpty ||
                    s.weeklyHours != null ||
                    s.todayHours != null) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Where & when',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final loc in s.locations)
                            _InfoRow(
                              icon: Icons.location_on_outlined,
                              text: loc,
                            ),
                          if (s.openToday != null)
                            _InfoRow(
                              icon: Icons.access_time,
                              text: s.openToday == true
                                  ? 'Open today ${s.todayHours ?? ''}'.trim()
                                  : 'Closed today',
                              color: s.openToday == true
                                  ? Colors.green.shade700
                                  : scheme.error,
                            ),
                          if (s.weeklyHours != null)
                            _InfoRow(
                              icon: Icons.calendar_month_outlined,
                              text: s.weeklyHours!,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],

                // ── Business ─────────────────────────────────────────────────
                if (s.businessId != null) ...[
                  const SizedBox(height: 24),
                  Card(
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      leading: const Icon(Icons.storefront_outlined),
                      title: Row(
                        children: [
                          Flexible(
                            child: Text(
                              s.businessName ?? 'View business',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (s.verified) ...[
                            const SizedBox(width: 4),
                            Icon(
                              Icons.verified,
                              size: 16,
                              color: scheme.primary,
                            ),
                          ],
                        ],
                      ),
                      subtitle: Text(
                        s.reviewCount > 0
                            ? '${s.rating.toStringAsFixed(1)} ★ · ${s.reviewCount} reviews'
                            : 'Offered by',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/business/${s.businessId}'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = color ?? theme.colorScheme.onSurface;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: c),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(color: c),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );
}
