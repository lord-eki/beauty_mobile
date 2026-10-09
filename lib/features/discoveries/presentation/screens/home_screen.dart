import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/discovery_providers.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/email_verification_banner.dart';
import '../../../../shared/widgets/phone_verification_banner.dart';
import '../widgets/discovery_widgets.dart';
import '../widgets/product_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme      = Theme.of(context);
    final categories = ref.watch(categoriesProvider);
    final featured   = ref.watch(featuredBusinessesProvider);
    final products   = ref.watch(latestProductsProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(categoriesProvider);
            ref.invalidate(latestProductsProvider);
            await ref.read(featuredBusinessesProvider.notifier).refresh();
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

              // ── Featured businesses 
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                  child: Text('Featured near you',
                      style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600)),
                ),
              ),

              featured.when(
                loading: () => SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverGrid.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.75,
                    children: List.generate(4, (_) => const ShimmerCard()),
                  ),
                ),
                error: (err, _) => SliverToBoxAdapter(
                  child: ErrorRetryWidget(
                    message: err.toString(),
                    onRetry: () =>
                        ref.read(featuredBusinessesProvider.notifier).refresh(),
                  ),
                ),
                data: (businesses) => SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  sliver: SliverGrid.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.75,
                    children: businesses
                        .map((b) => BusinessCard(
                      business: b,
                      onTap: () => context.push(
                        '/business/${b.id}',
                      ),
                    ))
                        .toList(),
                  ),
                ),
              ),

              // ── New products ───────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Text('New products',
                      style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600)),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 214,
                  child: products.when(
                    loading: () => ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: 3,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (_, _) => const SizedBox(
                          width: 150, child: ShimmerCard(height: 214)),
                    ),
                    error: (err, _) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text('Could not load products',
                          style: TextStyle(
                              color: theme.colorScheme.onSurfaceVariant)),
                    ),
                    data: (items) => items.isEmpty
                        ? Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 20),
                            child: Text('No products listed yet',
                                style: TextStyle(
                                    color:
                                        theme.colorScheme.onSurfaceVariant)),
                          )
                        : ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding:
                                const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 12),
                            itemBuilder: (ctx, i) => ProductCard(
                              product: items[i],
                              onTap: () =>
                                  context.push('/product/${items[i].id}'),
                            ),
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