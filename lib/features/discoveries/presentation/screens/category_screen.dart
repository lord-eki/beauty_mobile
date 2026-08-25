import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/discovery_providers.dart';
import '../widgets/discovery_widgets.dart';

class CategoryScreen extends ConsumerWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: categories.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => ErrorRetryWidget(
          message: err.toString(),
          onRetry: () => ref.invalidate(categoriesProvider),
        ),
        data: (list) {
          final topLevel = list.where((c) => c.isTopLevel).toList();
          if (topLevel.isEmpty) {
            return const Center(child: Text('No categories yet'));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.6,
            ),
            itemCount: topLevel.length,
            itemBuilder: (context, i) {
              final c = topLevel[i];
              return Card(
                child: InkWell(
                  onTap: () {
                    ref
                        .read(searchNotifierProvider.notifier)
                        .search(categoryId: c.id);
                    context.push('/search');
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (c.icon != null)
                          Icon(_iconFor(c.icon!), size: 28)
                        else
                          const Icon(Ionicons.barcode_outline, size: 28),
                        const SizedBox(height: 8),
                        Text(c.name,
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }


  IconData _iconFor(String icon) {
    switch (icon) {
      case 'hair':
      case 'scissors':
        return Ionicons.cut_outline;
      case 'nails':
        return Ionicons.hand_right_outline;
      case 'spa':
      case 'massage':
        return Ionicons.water_outline;
      case 'makeup':
        return Ionicons.brush_outline;
      default:
        return Ionicons.barcode_outline;
    }
  }
}