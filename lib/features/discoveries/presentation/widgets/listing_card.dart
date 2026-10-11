import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/bullet_description.dart';
import '../../../../shared/widgets/image_gallery.dart';
import '../../domain/entities/listing.dart';

/// Opens the right detail screen for a listing.
void openListing(BuildContext context, Listing l) =>
    context.push(l.isService ? '/service/${l.id}' : '/product/${l.id}');

/// A feed card that gives the customer almost everything at first glance:
/// swipeable photos with a count, price, business, location, timings and the
/// first few description points.
class ListingCard extends StatelessWidget {
  const ListingCard({super.key, required this.listing, required this.onTap});

  final Listing listing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = listing;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Photos ───────────────────────────────────────────────────────
            AspectRatio(
              aspectRatio: 16 / 10,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ImageGallery(
                    images: l.images,
                    zoomable: false,
                    placeholderIcon: l.isService
                        ? Icons.spa_outlined
                        : Icons.shopping_bag_outlined,
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: _Badge(
                      label: l.isService ? 'Service' : 'Product',
                      color: l.isService ? scheme.primary : scheme.secondary,
                    ),
                  ),
                  if (l.hasDiscount)
                    Positioned(
                      top: 40,
                      left: 10,
                      child: _Badge(label: 'Offer', color: scheme.error),
                    ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Title + price ──────────────────────────────────────────
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          l.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            l.priceLabel,
                            style: theme.textTheme.titleSmall?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w800),
                          ),
                          if (l.originalPriceLabel != null)
                            Text(
                              l.originalPriceLabel!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),

                  // ── Business + rating ──────────────────────────────────────
                  if (l.businessName != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.storefront_outlined,
                            size: 16, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            l.businessName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (l.verified) ...[
                          const SizedBox(width: 4),
                          Icon(Icons.verified, size: 15, color: scheme.primary),
                        ],
                        if (l.reviewCount > 0) ...[
                          const SizedBox(width: 10),
                          const Icon(Icons.star_rounded,
                              size: 16, color: Color(0xFFF5A623)),
                          const SizedBox(width: 2),
                          Text(
                            '${l.rating.toStringAsFixed(1)} (${l.reviewCount})',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ],

                  // ── Quick facts ────────────────────────────────────────────
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      if (l.primaryLocation != null)
                        _Fact(
                            icon: Icons.location_on_outlined,
                            text: l.primaryLocation!),
                      if (l.isService && l.durationMinutes != null)
                        _Fact(
                            icon: Icons.schedule,
                            text: '${l.durationMinutes} min'),
                      if (l.isService && l.isHomeService)
                        const _Fact(icon: Icons.home_outlined, text: 'Home service'),
                      if (l.openToday != null)
                        _Fact(
                          icon: Icons.access_time,
                          text: l.openToday == true
                              ? 'Today ${l.todayHours ?? ''}'.trim()
                              : 'Closed today',
                          color: l.openToday == true
                              ? Colors.green.shade700
                              : scheme.error,
                        ),
                      if (l.isProduct)
                        _Fact(
                          icon: Icons.inventory_2_outlined,
                          text: !l.inStock
                              ? 'Out of stock'
                              : (l.stockQuantity ?? 0) <= 5
                                  ? 'Only ${l.stockQuantity} left'
                                  : 'In stock',
                          color: !l.inStock ? scheme.error : null,
                        ),
                      if (l.isProduct && (l.brand ?? '').isNotEmpty)
                        _Fact(icon: Icons.sell_outlined, text: l.brand!),
                      if (l.categoryName != null)
                        _Fact(icon: Icons.category_outlined, text: l.categoryName!),
                    ],
                  ),

                  // ── Description points ─────────────────────────────────────
                  if (descriptionBullets(l.description).isNotEmpty) ...[
                    const SizedBox(height: 10),
                    BulletDescription(
                        text: l.description, maxItems: 3, compact: true),
                  ],

                  // ── Weekly hours ───────────────────────────────────────────
                  if (l.weeklyHours != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(Icons.calendar_month_outlined,
                            size: 15, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            l.weeklyHours!,
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(label,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700)),
      );
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text, this.color});
  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = color ?? theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: c),
        const SizedBox(width: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 210),
          child: Text(text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: c)),
        ),
      ],
    );
  }
}