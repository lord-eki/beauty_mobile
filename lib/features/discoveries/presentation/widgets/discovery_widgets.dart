import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../domain/entities/business.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/service.dart';

// ── Shimmer card (loading placeholder) ───────────────────────────────────────
// Shown while data is loading — much better UX than a spinner.

class ShimmerCard extends StatefulWidget {
  const ShimmerCard({super.key, this.height = 200});
  final double height;

  @override
  State<ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<ShimmerCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.4, end: 1.0).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Opacity(
        opacity: _anim.value,
        child: Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

// ── Business card ─────────────────────────────────────────────────────────────

class BusinessCard extends StatelessWidget {
  const BusinessCard({
    super.key,
    required this.business,
    required this.onTap,
  });

  final Business business;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final scheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color:        theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor),
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Thumbnail ────────────────────────────────────────────────
            SizedBox(
              height: 140,
              width: double.infinity,
              child: business.thumbnailUrl != null
                  ? CachedNetworkImage(
                imageUrl:   business.thumbnailUrl!,
                fit:        BoxFit.cover,
                placeholder: (_, _) => const ShimmerCard(height: 140),
                errorWidget: (_, _, _) => _PlaceholderImage(),
              )
                  : _PlaceholderImage(),
            ),

            // ── Info ─────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          business.businessName,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (business.isVerified)
                        Icon(Icons.verified, size: 16, color: scheme.primary),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (business.city != null)
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined,
                            size: 13,
                            color: scheme.onSurfaceVariant),
                        const SizedBox(width: 2),
                        Text(
                          business.city!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // Rating
                      Icon(Icons.star_rounded, size: 14, color: Colors.amber[700]),
                      const SizedBox(width: 2),
                      Text(
                        business.averageRating.toStringAsFixed(1),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        ' (${business.totalReviews})',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      // Type badge
                      _TypeBadge(type: business.businessType),
                    ],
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

class _PlaceholderImage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.spa_outlined,
        size: 40,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.type});
  final BusinessType type;

  @override
  Widget build(BuildContext context) {
    final label = switch (type) {
      BusinessType.services => 'Services',
      BusinessType.products => 'Products',
      BusinessType.both     => 'Both',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: Theme.of(context).colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

// ── Category chip ─────────────────────────────────────────────────────────────

class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final Category category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color:        isSelected ? scheme.primary : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          category.name,
          style: TextStyle(
            fontSize:   13,
            fontWeight: FontWeight.w500,
            color:      isSelected ? scheme.onPrimary : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

// ── Service tile ──────────────────────────────────────────────────────────────

class ServiceTile extends StatelessWidget {
  const ServiceTile({
    super.key,
    required this.service,
    required this.onTap,
  });

  final Service service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListTile(
      onTap:       onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 56,
          height: 56,
          child: service.thumbnailUrl != null
              ? CachedNetworkImage(
            imageUrl:    service.thumbnailUrl!,
            fit:         BoxFit.cover,
            placeholder: (_, __) => const ShimmerCard(height: 56),
            errorWidget: (_, __, ___) => Container(
              color: scheme.surfaceContainerHighest,
              child: Icon(Icons.spa_outlined,
                  color: scheme.onSurfaceVariant),
            ),
          )
              : Container(
            color: scheme.surfaceContainerHighest,
            child: Icon(Icons.spa_outlined, color: scheme.onSurfaceVariant),
          ),
        ),
      ),
      title: Text(service.name,
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.description != null)
            Text(service.description!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant)),
          const SizedBox(height: 4),
          Row(children: [
            if (service.priceMin != null)
              Text(
                service.hasPriceRange
                    ? 'KSh ${service.priceMin!.toStringAsFixed(0)} – ${service.priceMax!.toStringAsFixed(0)}'
                    : 'KSh ${service.priceMin!.toStringAsFixed(0)}',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: scheme.primary),
              ),
            if (service.durationMinutes != null) ...[
              const SizedBox(width: 8),
              Icon(Icons.timer_outlined, size: 12, color: scheme.onSurfaceVariant),
              const SizedBox(width: 2),
              Text('${service.durationMinutes} min',
                  style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant)),
            ],
            if (service.isHomeService) ...[
              const SizedBox(width: 8),
              Icon(Icons.home_outlined, size: 12, color: scheme.primary),
              const SizedBox(width: 2),
              Text('Home visit',
                  style: TextStyle(fontSize: 11, color: scheme.primary)),
            ],
          ]),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}


class ErrorRetryWidget extends StatelessWidget {
  const ErrorRetryWidget({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded, size: 48, color: scheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant)),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon:  const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}