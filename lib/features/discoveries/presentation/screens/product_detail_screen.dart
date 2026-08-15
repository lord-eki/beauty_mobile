import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: fetch product details via productId from a products/discovery provider.
    return Scaffold(
      appBar: AppBar(title: const Text('Product Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Product #$productId', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text('Description, price, and stock go here.'),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: () {
            // TODO: add to cart via a cart provider
          },
          child: const Text('Add to cart'),
        ),
      ),
    );
  }
}