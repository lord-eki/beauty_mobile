import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/empty_state_card.dart';

class DashboardInventoryScreen extends ConsumerWidget {
  const DashboardInventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: wire up a provider that tracks stock levels for products.
    return Scaffold(
      appBar: AppBar(title: const Text('Inventory')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: EmptyStateCard(
            icon: Icons.inventory_2_rounded,
            title: 'No inventory data yet',
            message: 'Stock levels for your products will appear here once inventory tracking is set up.',
          ),
        ),
      ),
    );
  }
}