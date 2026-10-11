import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/discovery_providers.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/email_verification_banner.dart';
import '../../../../shared/widgets/phone_verification_banner.dart';
import '../widgets/discovery_widgets.dart';
import '../../domain/entities/listing.dart';
import '../widgets/listing_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme      = Theme.of(context);
    final categories = ref.watch(categoriesProvider);
    final feed       = ref.watch(homeFeedProvider);
    final feedType   = ref.read(homeFeedProvider.notifier).type;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(categoriesProvider);
            await ref.read(homeFeedProvider.notifier).refresh();
          },
          child: CustomScrollView(
            slivers: [
              // ── Header ────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Beauty Marketplace',
                          style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('Discover beauty services near you',
                          style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant)),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: () => context.go(AppRoutes.search),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(children: [
                            Icon(Ionicons.search_outline,
                                color: theme.colorScheme.onSurfaceVariant),
                            const SizedBox(width: 10),
                            Text('Search services, salons...',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant)),
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Verification reminders ───────────────────────────────────
              const SliverToBoxAdapter(child: PhoneVerificationBanner()),
              const SliverToBoxAdapter(child: EmailVerificationBanner()),

              // ── Categories ────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                      child: Text('Browse by category',
                          style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600)),
                    ),
                    SizedBox(
                      height: 40,
                      child: categories.when(
                        loading: () => ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: 5,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (_, _) => const ShimmerCard(height: 40),
                        ),
                        error: (err, _) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text('Could not load categories',
                              style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant)),
                        ),
                        data: (cats) => ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: cats.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (ctx, i) => CategoryChip(
                            category:   cats[i],
                            isSelected: false,
                            onTap: () => context.push(
                              AppRoutes.search,
                              extra: {'categoryId': cats[i].id},
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Latest listings (services + products) ──────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  child: Text('Latest listings',
                      style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600)),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      for (final f in <(String, ListingType?)>[
                        ('All', null),
                        ('Services', ListingType.service),
                        ('Products', ListingType.product),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(f.$1),
                            selected: feedType == f.$2,
                            onSelected: (_) => ref
                                .read(homeFeedProvider.notifier)
                                .setType(f.$2),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              feed.when(
                loading: () => SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  sliver: SliverList.separated(
                    itemCount: 2,
                    separatorBuilder: (_, _) => const SizedBox(height: 16),
                    itemBuilder: (_, _) => const ShimmerCard(height: 320),
                  ),
                ),
                error: (err, _) => SliverToBoxAdapter(
                  child: ErrorRetryWidget(
                    message: err is Failure
                        ? err.message
                        : 'Could not load listings',
                    onRetry: () =>
                        ref.read(homeFeedProvider.notifier).refresh(),
                  ),
                ),
                data: (items) => items.isEmpty
                    ? SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: Text('Nothing listed yet — check back soon',
                                style: TextStyle(
                                    color: theme.colorScheme.onSurfaceVariant)),
                          ),
                        ),
                      )
                    : SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                        sliver: SliverList.separated(
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 16),
                          itemBuilder: (ctx, i) => ListingCard(
                            listing: items[i],
                            onTap: () => openListing(ctx, items[i]),
                          ),
                        ),
                      ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
    );
  }
}