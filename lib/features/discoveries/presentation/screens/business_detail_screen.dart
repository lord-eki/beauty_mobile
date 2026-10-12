import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/discovery_providers.dart';
import '../widgets/discovery_widgets.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/utils/external_links.dart';
import '../../../chat/presentation/widgets/chat_launcher.dart';

class BusinessDetailScreen extends ConsumerWidget {
  const BusinessDetailScreen({super.key, required this.businessId});
  final String businessId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // businessDetailProvider is a family provider — pass businessId as the key
    final detail = ref.watch(businessDetailProvider(businessId));
    final theme  = Theme.of(context);

    return Scaffold(
      body: detail.when(
        loading: () => const _DetailSkeleton(),
        error: (err, _) => Scaffold(
          appBar: AppBar(),
          body: ErrorRetryWidget(
            message: err.toString(),
            onRetry: () => ref.invalidate(businessDetailProvider(businessId)),
          ),
        ),
        data: (business) => CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 240,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: business.thumbnailUrl != null
                    ? CachedNetworkImage(
                  imageUrl:   business.thumbnailUrl!,
                  fit:        BoxFit.cover,
                  errorWidget: (_, _, _) => Container(
                    color: theme.colorScheme.surfaceContainerHighest,
                  ),
                )
                    : Container(
                  color: theme.colorScheme.primaryContainer,
                  child: Icon(Ionicons.business_outline,
                      size: 64,
                      color: theme.colorScheme.onPrimaryContainer),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text(business.businessName,
                            style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700)),
                      ),
                      if (business.isVerified)
                        Chip(
                          avatar: Icon(Ionicons.shield_half_outline,
                              size: 14, color: theme.colorScheme.primary),
                          label: const Text('Verified'),
                          padding: EdgeInsets.zero,
                        ),
                    ]),
                    const SizedBox(height: 8),

                    Row(children: [
                      Icon(Ionicons.star_outline,
                          size: 18, color: Colors.amber[700]),
                      const SizedBox(width: 4),
                      Text(business.averageRating.toStringAsFixed(1),
                          style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600)),
                      Text(' · ${business.totalReviews} reviews',
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant)),
                    ]),
                    const SizedBox(height: 12),

                    // ── Location ─────────────────────────────────────────
                    if (business.primaryLocation != null)
                      Row(children: [
                        Icon(Ionicons.location_outline,
                            size: 16,
                            color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${business.primaryLocation!.address}, ${business.primaryLocation!.city}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ),
                      ]),
                    const SizedBox(height: 16),

                    if (business.description != null) ...[
                      Text(business.description!,
                          style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 20),
                    ],

                    Wrap(spacing: 12, runSpacing: 8, children: [
                      FilledButton.tonalIcon(
                        onPressed: () => messageBusiness(
                          context,
                          ref,
                          businessId: business.id,
                          businessName: business.businessName,
                        ),
                        icon: const Icon(Ionicons.chatbubble_ellipses_outline,
                            size: 18),
                        label: const Text('Message'),
                      ),
                      if ((business.whatsapp ?? '').trim().isNotEmpty)
                        OutlinedButton.icon(
                          onPressed: () => ExternalLinks.whatsApp(
                            context,
                            business.whatsapp!,
                            message:
                                'Hi ${business.businessName}, I found you on Beauty Marketplace.',
                          ),
                          icon: const Icon(Ionicons.logo_whatsapp, size: 18),
                          label: const Text('WhatsApp'),
                        ),
                      if ((business.instagram ?? '').trim().isNotEmpty)
                        OutlinedButton.icon(
                          onPressed: () =>
                              ExternalLinks.instagram(context, business.instagram!),
                          icon: const Icon(Ionicons.logo_instagram, size: 18),
                          label: const Text('Instagram'),
                        ),
                      if ((business.website ?? '').trim().isNotEmpty)
                        OutlinedButton.icon(
                          onPressed: () =>
                              ExternalLinks.website(context, business.website!),
                          icon: const Icon(Ionicons.globe_outline, size: 18),
                          label: const Text('Website'),
                        ),
                    ]),
                    const SizedBox(height: 24),

                    if (business.services.isNotEmpty) ...[
                      Text('Services',
                          style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      ...business.services.map((s) => ServiceTile(
                        service: s,
                        onTap: () => AppRoutes.goToAvailability(
                          context,
                          serviceId: s.id,
                          businessId: business.id,
                          serviceName: s.name,
                          businessName: business.businessName,
                          servicePrice: s.priceMin,
                          durationMinutes: s.durationMinutes,
                        ),
                      )),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // ── Book now button (floating) ─────────────────────────────────────────
      bottomNavigationBar: detail.maybeWhen(
        data: (business) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: ElevatedButton(
              onPressed: business.services.isNotEmpty
                  ? () {
                final s = business.services.first;
                AppRoutes.goToAvailability(
                  context,
                  serviceId: s.id,
                  businessId: business.id,
                  serviceName: s.name,
                  businessName: business.businessName,
                  servicePrice: s.priceMin,
                  durationMinutes: s.durationMinutes,
                );
              }
                  : null,
              child: const Text('Book now'),
            ),
          ),
        ),
        orElse: () => null,
      ),
    );
  }
}

/// Skeleton shown while the detail is loading
class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverAppBar(expandedHeight: 240, pinned: true),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShimmerCard(height: 32),
                const SizedBox(height: 12),
                const ShimmerCard(height: 20),
                const SizedBox(height: 12),
                const ShimmerCard(height: 80),
                const SizedBox(height: 20),
                ...List.generate(3, (_) => const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: ShimmerCard(height: 72),
                )),
              ],
            ),
          ),
        ),
      ],
    );
  }
}