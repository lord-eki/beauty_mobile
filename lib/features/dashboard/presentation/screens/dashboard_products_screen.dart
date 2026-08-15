import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardProductsScreen extends ConsumerWidget {
  const DashboardProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: wire up a provider that lists this business's products.
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // TODO: navigate to add-product form
            },
          ),
        ],
      ),
      body: const Center(child: Text('No products yet')),
    );
  }
}