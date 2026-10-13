import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons_plus/ionicons_plus.dart';

import '../../../../core/errors/failures.dart';
import '../../../../shared/widgets/empty_state_card.dart';
import '../../../../shared/widgets/shimmer_box.dart';
import '../../domain/entities/product.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/listing_quota.dart';
import '../widgets/manage_card.dart';
import '../widgets/product_form_sheet.dart';

String _money(num v) =>
    'KSh ${v.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}';

class DashboardProductsScreen extends ConsumerWidget {
  const DashboardProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(businessProductsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Products'),
        actions: [
          IconButton(
            icon: const Icon(Ionicons.add_circle_outline),
            onPressed: () async {
              if (await ensureCanAddListing(context, ref) && context.mounted) {
                _openForm(context);
              }
            },
          ),
        ],
      ),
      body: products.when(
        loading: () => const _Skeleton(),
        error: (err, _) =>
            Center(child: Text(err is Failure ? err.message : err.toString())),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: EmptyStateCard(
                  icon: Icons.storefront_rounded,
                  title: 'No products yet',
                  message:
                      'Products you list will appear here for customers to shop.',
                  action: TextButton(
                    onPressed: () async {
              if (await ensureCanAddListing(context, ref) && context.mounted) {
                _openForm(context);
              }
            },
                    child: const Text('Add your first product'),
                  ),
                ),
              ),
            );
          }

          return Column(
            children: [
              const ListingQuotaBanner(),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () =>
                      ref.read(businessProductsProvider.notifier).refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (ctx, i) => _ProductRow(product: list[i]),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

void _openForm(BuildContext context, {Product? existing}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => ProductFormSheet(existing: existing),
  );
}

class _ProductRow extends ConsumerWidget {
  const _ProductRow({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = product;
    return ManageCard(
      images: p.images,
      title: p.name,
      priceText: _money(p.effectivePrice),
      originalPriceText: p.hasDiscount ? _money(p.price) : null,
      meta: [
        if (p.brand != null && p.brand!.isNotEmpty) p.brand!,
        if (p.categoryName != null) p.categoryName!,
        p.inStock ? '${p.stockQuantity} in stock' : null,
      ].whereType<String>().join(' · '),
      warning: p.inStock ? null : 'Out of stock',
      description: p.description,
      isActive: p.isActive,
      onAction: (action) async {
        final notifier = ref.read(dashboardManagementNotifierProvider.notifier);
        final messenger = ScaffoldMessenger.of(context);

        switch (action) {
          case ManageAction.edit:
            _openForm(context, existing: p);
          case ManageAction.toggleActive:
            final f = await notifier.setProductActive(p.id, !p.isActive);
            messenger.showSnackBar(SnackBar(
              content: Text(
                  f?.message ?? (p.isActive ? 'Product hidden' : 'Product is live')),
            ));
          case ManageAction.delete:
            if (!await confirmDelete(context, p.name)) return;
            final f = await notifier.deleteProduct(p.id);
            messenger.showSnackBar(
                SnackBar(content: Text(f?.message ?? 'Product deleted')));
        }
      },
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => const Card(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Row(
            children: [
              ShimmerBox(width: 84, height: 84, borderRadius: 12),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(width: 140, height: 14),
                    SizedBox(height: 8),
                    ShimmerBox(width: 80, height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}