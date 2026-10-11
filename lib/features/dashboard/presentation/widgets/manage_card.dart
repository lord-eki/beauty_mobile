import 'package:flutter/material.dart';

import '../../../../shared/widgets/bullet_description.dart';

enum ManageAction { edit, toggleActive, delete }

/// A row in "My services" / "My products": photo, key facts, status and a
/// menu to edit, hide/show or delete the posting.
class ManageCard extends StatelessWidget {
  const ManageCard({
    super.key,
    required this.images,
    required this.title,
    required this.priceText,
    required this.isActive,
    required this.onAction,
    this.originalPriceText,
    this.meta,
    this.warning,
    this.description,
    this.onTap,
  });

  final List<String> images;
  final String title;
  final String priceText;
  final String? originalPriceText;
  final String? meta;
  final String? warning;
  final String? description;
  final bool isActive;
  final ValueChanged<ManageAction> onAction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap ?? () => onAction(ManageAction.edit),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Photo with count
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 84,
                  height: 84,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      images.isEmpty
                          ? Container(
                              color: scheme.surfaceContainerHighest,
                              child: Icon(Icons.image_outlined,
                                  color: scheme.onSurfaceVariant),
                            )
                          : Image.network(
                              images.first,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                color: scheme.surfaceContainerHighest,
                                child: Icon(Icons.broken_image_outlined,
                                    color: scheme.onSurfaceVariant),
                              ),
                            ),
                      if (images.length > 1)
                        Positioned(
                          right: 4,
                          bottom: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text('${images.length} photos',
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 10)),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                        ),
                        SizedBox(
                          width: 32,
                          height: 32,
                          child: PopupMenuButton<ManageAction>(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.more_vert, size: 20),
                            onSelected: onAction,
                            itemBuilder: (_) => [
                              const PopupMenuItem(
                                value: ManageAction.edit,
                                child: ListTile(
                                  dense: true,
                                  leading: Icon(Icons.edit_outlined),
                                  title: Text('Edit'),
                                ),
                              ),
                              PopupMenuItem(
                                value: ManageAction.toggleActive,
                                child: ListTile(
                                  dense: true,
                                  leading: Icon(isActive
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined),
                                  title: Text(isActive
                                      ? 'Hide from customers'
                                      : 'Show to customers'),
                                ),
                              ),
                              PopupMenuItem(
                                value: ManageAction.delete,
                                child: ListTile(
                                  dense: true,
                                  leading: Icon(Icons.delete_outline,
                                      color: scheme.error),
                                  title: Text('Delete',
                                      style: TextStyle(color: scheme.error)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(priceText,
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w700)),
                        if (originalPriceText != null) ...[
                          const SizedBox(width: 6),
                          Text(originalPriceText!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  decoration: TextDecoration.lineThrough)),
                        ],
                      ],
                    ),
                    if (meta != null) ...[
                      const SizedBox(height: 2),
                      Text(meta!,
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant)),
                    ],
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _Chip(
                          label: isActive ? 'Live' : 'Hidden',
                          color: isActive ? Colors.green.shade700 : Colors.grey,
                        ),
                        if (warning != null)
                          _Chip(label: warning!, color: scheme.error),
                      ],
                    ),
                    if (descriptionBullets(description).isNotEmpty) ...[
                      const SizedBox(height: 6),
                      BulletDescription(
                          text: description, maxItems: 2, compact: true),
                    ],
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

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(label,
            style: TextStyle(
                color: color, fontSize: 11, fontWeight: FontWeight.w600)),
      );
}

/// Asks before deleting. Returns true when the user confirms.
Future<bool> confirmDelete(BuildContext context, String name) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete this posting?'),
      content: Text(
          '"$name" will be removed from the marketplace along with its photos. This cannot be undone.'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return ok ?? false;
}