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
import '../../../chat/presentation/widgets/message_bell.dart';
import '../../../orders/presentation/providers/order_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final categories = ref.watch(categoriesProvider);
    final feed = ref.watch(homeFeedProvider);
    final feedType = ref.read(homeFeedProvider.notifier).type;
    final isOffline =
        feed.hasValue && ref.read(homeFeedProvider.notifier).isOffline;
    final viewMode = ref.watch(listingViewModeProvider);
    final cartCount = ref
        .watch(cartProvider)
        .fold<int>(0, (sum, i) => sum + i.quantity);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beauty Marketplace'),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Ionicons.search_outline),
            onPressed: () => context.go(AppRoutes.search),
          ),
          MessageBell(),
          IconButton(
            tooltip: 'Cart',
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Ionicons.cart_outline),
            ),
            onPressed: () => context.push(AppRoutes.cart),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(categoriesProvider);
            await ref.read(homeFeedProvider.notifier).refresh();
          },
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (n.metrics.axis == Axis.vertical &&
                  n.metrics.extentAfter < 400) {
                ref.read(homeFeedProvider.notifier).loadMore();
              }

              return false;
            },
            child: CustomScrollView(
              slivers: [
                //  Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Discover beauty services near you',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: () => context.go(AppRoutes.search),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Ionicons.search_outline,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Search services, salons...',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                //  Verification reminders 
                const SliverToBoxAdapter(child: PhoneVerificationBanner()),
                const SliverToBoxAdapter(child: EmailVerificationBanner()),

                //  Offline notice
                if (isOffline)
                  SliverToBoxAdapter(
                    child: _OfflineBanner(
                      onRetry: () =>
                          ref.read(homeFeedProvider.notifier).refresh(),
                    ),
                  ),

                //  Categories 
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                        child: Text(
                          'Browse by category',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 40,
                        child: categories.when(
                          loading: () => ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: 5,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (_, _) =>
                                const ShimmerCard(height: 40),
                          ),
                          error: (err, _) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              'Could not load categories',
                              style: TextStyle(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          data: (cats) => ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: cats.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (ctx, i) => CategoryChip(
                              category: cats[i],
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

                //  Latest listings
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Latest listings',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const ViewModeToggle(),
                      ],
                    ),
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
                              child: Text(
                                'Nothing listed yet — check back soon',
                                style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        )
                      : SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                          sliver: SliverListings(
                            items: items,
                            mode: viewMode,
                            onTap: (l) => openListing(context, l),
                          ),
                        ),
                ),
                if(ref.read(homeFeedProvider.notifier).hasNext)
                const SliverToBoxAdapter(
                  child: Padding(padding: EdgeInsetsGeometry.all(20), child: Center(child: CircularProgressIndicator(strokeWidth: 2,),),),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Ionicons.cloud_offline_outline,
            size: 18,
            color: scheme.onSecondaryContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "You're offline — showing your last saved listings",
              style: TextStyle(
                fontSize: 12.5,
                color: scheme.onSecondaryContainer,
              ),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
