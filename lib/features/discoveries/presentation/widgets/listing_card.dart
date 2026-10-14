import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons_plus/ionicons_plus.dart';

import '../../../../shared/widgets/bullet_description.dart';
import '../../../../shared/widgets/image_gallery.dart';
import '../../domain/entities/listing.dart';
import '../providers/discovery_providers.dart';

/// Opens the right detail screen for a listing.
void openListing(BuildContext context, Listing l) =>
    context.push(l.isService ? '/service/${l.id}' : '/product/${l.id}');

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
            // ── Photos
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
                  if (l.isBoosted)
                    Positioned(
                      top: 10,
                      bottom: 10,
                      child: _Badge(label: 'Featured', color: scheme.primary),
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
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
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
                              fontWeight: FontWeight.w800,
                            ),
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
                        Icon(
                          Icons.storefront_outlined,
                          size: 16,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            l.businessName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (l.verified) ...[
                          const SizedBox(width: 4),
                          Icon(Icons.verified, size: 15, color: scheme.primary),
                        ],
                        if (l.reviewCount > 0) ...[
                          const SizedBox(width: 10),
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: Color(0xFFF5A623),
                          ),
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
                          icon: Ionicons.location_outline,
                          text: l.primaryLocation!,
                        ),
                      if (l.isService && l.durationMinutes != null)
                        _Fact(
                          icon: Ionicons.time_outline,
                          text: '${l.durationMinutes} min',
                        ),
                      if (l.isService && l.isHomeService)
                        const _Fact(
                          icon: Ionicons.home_outline,
                          text: 'Home service',
                        ),
                      if (l.openToday != null)
                        _Fact(
                          icon: Ionicons.timer_outline,
                          text: l.openToday == true
                              ? 'Today ${l.todayHours ?? ''}'.trim()
                              : 'Closed today',
                          color: l.openToday == true
                              ? Colors.green.shade700
                              : scheme.error,
                        ),
                      if (l.isProduct)
                        _Fact(
                          icon: Ionicons.bag_remove_outline,
                          text: !l.inStock
                              ? 'Out of stock'
                              : (l.stockQuantity ?? 0) <= 5
                              ? 'Only ${l.stockQuantity} left'
                              : 'In stock',
                          color: !l.inStock ? scheme.error : null,
                        ),
                      if (l.isProduct && (l.brand ?? '').isNotEmpty)
                        _Fact(icon: Ionicons.pricetag_outline, text: l.brand!),
                      if (l.categoryName != null)
                        _Fact(
                          icon: Ionicons.file_tray_full_outline,
                          text: l.categoryName!,
                        ),
                    ],
                  ),

                  // ── Description points ─────────────────────────────────────
                  if (descriptionBullets(l.description).isNotEmpty) ...[
                    const SizedBox(height: 10),
                    BulletDescription(
                      text: l.description,
                      maxItems: 3,
                      compact: true,
                    ),
                  ],

                  // ── Weekly hours ───────────────────────────────────────────
                  if (l.weeklyHours != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_month_outlined,
                          size: 15,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            l.weeklyHours!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: onTap,
                      label: const Text('View Details'),
                      icon: Icon(
                        Ionicons.arrow_forward_circle_outline,
                        size: 18,
                      ),
                    ),
                  ),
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
    child: Text(
      label,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    ),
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
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: c),
          ),
        ),
      ],
    );
  }
}

class ListingGridCard extends StatelessWidget {
  const ListingGridCard({
    super.key,
    required this.listing,
    required this.onTap,
  });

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
            AspectRatio(
              aspectRatio: 1.15,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ImageGallery(
                    images: l.images,
                    zoomable: false,
                    compact: true,
                    placeholderIcon: l.isService
                        ? Icons.spa_outlined
                        : Icons.shopping_bag_outlined,
                  ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: _Badge(
                      label: l.isService ? 'Service' : 'Product',
                      color: l.isService ? scheme.primary : scheme.secondary,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l.priceLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    if (l.businessName != null)
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              l.businessName!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          if (l.verified) ...[
                            const SizedBox(width: 3),
                            Icon(
                              Icons.verified,
                              size: 13,
                              color: scheme.primary,
                            ),
                          ],
                        ],
                      ),
                    if (l.primaryLocation != null)
                      Row(
                        children: [
                          Icon(
                            Ionicons.location_outline,
                            size: 12,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              l.primaryLocation!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      height: 32,
                      child: FilledButton.tonal(
                        onPressed: onTap,
                        style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                        child: const Text('View details'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact row: small photo on the left, key facts on the right.
class ListingTile extends StatelessWidget {
  const ListingTile({super.key, required this.listing, required this.onTap});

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
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 92,
                  height: 92,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      l.images.isEmpty
                          ? Container(
                              color: scheme.surfaceContainerHighest,
                              child: Icon(
                                l.isService
                                    ? Icons.spa_outlined
                                    : Icons.shopping_bag_outlined,
                                color: scheme.onSurfaceVariant,
                              ),
                            )
                          : CachedNetworkImage(
                              imageUrl: l.images.first,
                              fit: BoxFit.cover,
                              errorWidget: (_, _, _) => Container(
                                color: scheme.surfaceContainerHighest,
                              ),
                            ),
                      if (l.images.length > 1)
                        Positioned(
                          right: 4,
                          bottom: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '+${l.images.length - 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l.priceLabel,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    if (l.businessName != null)
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              l.businessName!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          if (l.verified) ...[
                            const SizedBox(width: 3),
                            Icon(
                              Icons.verified,
                              size: 13,
                              color: scheme.primary,
                            ),
                          ],
                          if (l.reviewCount > 0) ...[
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: Color(0xFFF5A623),
                            ),
                            Text(
                              l.rating.toStringAsFixed(1),
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        if (l.primaryLocation != null) l.primaryLocation!,
                        if (l.isService && l.durationMinutes != null)
                          '${l.durationMinutes} min',
                        if (l.isProduct)
                          (l.inStock ? 'In stock' : 'Out of stock'),
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (l.openToday != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        l.openToday == true
                            ? 'Open today ${l.todayHours ?? ''}'.trim()
                            : 'Closed today',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: l.openToday == true
                              ? Colors.green.shade700
                              : scheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: onTap,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          minimumSize: const Size(0, 28),
                          padding: EdgeInsets.zero,
                        ),
                        child: const Text('Details ›'),
                      ),
                    ),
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

/// Renders listings as cards, a 2-column grid, or compact tiles.
class SliverListings extends StatelessWidget {
  const SliverListings({
    super.key,
    required this.items,
    required this.mode,
    required this.onTap,
  });

  final List<Listing> items;
  final ListingViewMode mode;
  final void Function(Listing) onTap;

  @override
  Widget build(BuildContext context) {
    switch (mode) {
      case ListingViewMode.grid:
        return SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 308,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) =>
              ListingGridCard(listing: items[i], onTap: () => onTap(items[i])),
        );
      case ListingViewMode.tiles:
        return SliverList.separated(
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, i) =>
              ListingTile(listing: items[i], onTap: () => onTap(items[i])),
        );
      case ListingViewMode.cards:
        return SliverList.separated(
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 16),
          itemBuilder: (_, i) =>
              ListingCard(listing: items[i], onTap: () => onTap(items[i])),
        );
    }
  }
}

/// Three-way switch: big cards · two per row · compact list.
class ViewModeToggle extends ConsumerWidget {
  const ViewModeToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(listingViewModeProvider);
    return SegmentedButton<ListingViewMode>(
      showSelectedIcon: false,
      style: const ButtonStyle(
        visualDensity: VisualDensity(horizontal: -3, vertical: -3),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 6)),
      ),
      segments: const [
        ButtonSegment(
          value: ListingViewMode.cards,
          icon: Icon(Ionicons.layers_outline, size: 18),
          tooltip: 'Cards',
        ),
        ButtonSegment(
          value: ListingViewMode.grid,
          icon: Icon(Ionicons.grid_outline, size: 18),
          tooltip: 'Grid',
        ),
        ButtonSegment(
          value: ListingViewMode.tiles,
          icon: Icon(Ionicons.list_outline, size: 18),
          tooltip: 'List',
        ),
      ],
      selected: {mode},
      onSelectionChanged: (s) =>
          ref.read(listingViewModeProvider.notifier).set(s.first),
    );
  }
}
