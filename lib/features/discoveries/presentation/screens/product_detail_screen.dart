import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons_plus/ionicons_plus.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/router/auth_guard.dart';
import '../../../dashboard/domain/entities/product.dart';
import '../../../orders/domain/entities/cart_item.dart';
import '../../../orders/presentation/providers/order_providers.dart';
import '../../../../shared/widgets/bullet_description.dart';
import '../../../../shared/widgets/image_gallery.dart';
import '../../../chat/presentation/widgets/chat_launcher.dart';
import '../providers/discovery_providers.dart';
import '../widgets/discovery_widgets.dart';

String _money(num v) =>
    'KSh ${v.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}';

class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(productDetailProvider(widget.productId));
    final product = async.value;

    return Scaffold(
      appBar: product == null ? AppBar() : null,
      body: async.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(16),
          child: ShimmerCard(height: 320),
        ),
        error: (err, _) => ErrorRetryWidget(
          message: err is Failure ? err.message : 'Could not load this product',
          onRetry: () =>
              ref.invalidate(productDetailProvider(widget.productId)),
        ),
        data: (p) => _Content(product: p),
      ),
      bottomNavigationBar: product == null ? null : _buildBottomBar(product),
    );
  }

  // ── Add to cart bar ───────────────────────────────────────────────────────

  Widget _buildBottomBar(Product p) {
    final theme = Theme.of(context);
    final cart = ref.watch(cartProvider);
    final inCart = cart
        .where((i) => i.productId == p.id)
        .fold<int>(0, (sum, i) => sum + i.quantity);

    // How many more units the customer may still add.
    final maxQty = (p.stockQuantity - inCart).clamp(0, 99);
    final qty = maxQty == 0 ? 0 : _qty.clamp(1, maxQty);

    Widget button;
    if (!p.inStock) {
      button = const FilledButton(onPressed: null, child: Text('Out of stock'));
    } else if (maxQty == 0) {
      button = OutlinedButton(
        onPressed: () => context.push(AppRoutes.cart),
        child: const Text('All available units are in your cart'),
      );
    } else {
      button = FilledButton(
        onPressed: () => _addToCart(p, qty),
        child: Text('Add to cart · ${_money(p.effectivePrice * qty)}'),
      );
    }

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          border: Border(
            top: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: Row(
          children: [
            if (maxQty > 0) ...[
              _QtyStepper(
                value: qty,
                max: maxQty,
                onChanged: (v) => setState(() => _qty = v),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(child: SizedBox(height: 48, child: button)),
          ],
        ),
      ),
    );
  }

  void _addToCart(Product p, int qty) {
    // Guests are sent to sign in, then returned to this page.
    ref.requireAuth(context, () {
      if (p.businessProfileId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('This product cannot be ordered right now'),
          ),
        );
        return;
      }
      ref
          .read(cartProvider.notifier)
          .add(
            CartItem(
              productId: p.id,
              businessProfileId: p.businessProfileId!,
              businessName: p.businessName ?? 'Seller',
              productName: p.name,
              thumbnailUrl: p.images.isEmpty ? null : p.images.first,
              price: p.price,
              discountedPrice: p.hasDiscount ? p.effectivePrice : null,
              quantity: qty,
              sku: p.sku,
            ),
          );
      setState(() => _qty = 1);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('${p.name} added to cart'),
            action: SnackBarAction(
              label: 'View cart',
              onPressed: () => context.push(AppRoutes.cart),
            ),
          ),
        );
    });
  }
}

// ── Scrollable content ───────────────────────────────────────────────────────

class _Content extends StatelessWidget {
  const _Content({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = product;

    final stockLabel = !p.inStock
        ? 'Out of stock'
        : p.stockQuantity <= 5
        ? 'Only ${p.stockQuantity} left'
        : 'In stock';
    final stockColor = !p.inStock
        ? scheme.error
        : p.stockQuantity <= 5
        ? Colors.orange.shade800
        : Colors.green.shade700;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 360,
          flexibleSpace: FlexibleSpaceBar(
            background: ImageGallery(
              images: p.images,
              placeholderIcon: Icons.shopping_bag_outlined,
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
                    if (p.categoryName != null)
                      _Pill(label: p.categoryName!, color: scheme.primary),
                    _Pill(label: stockLabel, color: stockColor),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  p.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (p.brand != null && p.brand!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    p.brand!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      _money(p.effectivePrice),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (p.hasDiscount) ...[
                      const SizedBox(width: 10),
                      Text(
                        _money(p.price),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _Pill(
                        label: '-${p.discountPercentage}%',
                        color: scheme.error,
                      ),
                    ],
                  ],
                ),
                if (p.description != null &&
                    p.description!.trim().isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Description',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  BulletDescription(text: p.description),
                ],
                if (p.specifications.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Details',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...p.specifications.entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 120,
                            child: Text(
                              e.key,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              e.value,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (p.businessProfileId != null) ...[
                  const SizedBox(height: 24),
                  Card(
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      leading: const Icon(Ionicons.storefront_outline),
                      title: Text(p.businessName ?? 'View seller'),
                      subtitle: const Text('Sold by'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          context.push('/business/${p.businessProfileId}'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Consumer(
                    builder: (ctx, ref, _) => SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => messageBusiness(
                          ctx,
                          ref,
                          businessId: p.businessProfileId!,
                          businessName: p.businessName ?? 'Seller',
                        ),
                        icon: const Icon(
                          Ionicons.chatbox_ellipses_outline,
                          size: 18,
                        ),
                        label: const Text('Message the seller'),
                      ),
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

// ── Small widgets ────────────────────────────────────────────────────────────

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

class _QtyStepper extends StatelessWidget {
  const _QtyStepper({
    required this.value,
    required this.max,
    required this.onChanged,
  });

  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.primary),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Ionicons.remove_circle_outline),
            color: scheme.primary,
            onPressed: value > 1 ? () => onChanged(value - 1) : null,
          ),
          SizedBox(
            width: 24,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Ionicons.add_circle_outline),
            color: scheme.primary,
            onPressed: value < max ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}
