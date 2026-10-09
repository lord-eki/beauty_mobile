import 'package:flutter/material.dart';
import '../../../dashboard/domain/entities/product.dart';
import 'package:ionicons_plus/ionicons_plus.dart';


class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.onTap});

  final Product product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SizedBox(
      width: 150,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AspectRatio(
                aspectRatio: 1,
                child: product.images.isEmpty
                    ? _placeholder(scheme)
                    : Image.network(
                        product.images.first,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _placeholder(scheme),
                        loadingBuilder: (ctx, child, progress) =>
                            progress == null ? child : _placeholder(scheme),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Text(
                  'KSh ${product.effectivePrice.toStringAsFixed(0)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.primary, fontWeight: FontWeight.w700),
                ),
                if (product.hasDiscount) ...[
                  const SizedBox(width: 6),
                  Text(
                    product.price.toStringAsFixed(0),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(ColorScheme scheme) => Container(
        color: scheme.surfaceContainerHighest,
        child: Icon(Ionicons.basket_outline,
            color: scheme.onSurfaceVariant, size: 32),
      );
}