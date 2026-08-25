import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/dashboard_providers.dart';
import '../../../discoveries/presentation/providers/discovery_providers.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/validators.dart';

class DashboardProductsScreen extends ConsumerWidget {
  const DashboardProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myProfile = ref.watch(myBusinessProfileProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Products'),
        actions: [
          IconButton(
            icon: const Icon(Ionicons.add_circle_outline),
            onPressed: () => _showAddProductSheet(context, ref),
          ),
        ],
      ),
      body: myProfile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Text(err is Failure ? err.message : err.toString()),
        ),
        data: (profile) {
          // Note: In a real app, you might have a dedicated products provider.
          // For now, we'll try to get them from the business detail if available.
          final businessDetail = ref.watch(businessDetailProvider(profile.id));
          
          return businessDetail.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text('Error loading business data')),
            data: (business) {
              // Assuming 'business' might have a products list or similar. 
              // If not yet in the entity, we show an empty state.
              final products = []; // business.products if it exists

              if (products.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Ionicons.cart_outline, size: 64, color: scheme.outline),
                      const SizedBox(height: 16),
                      Text('No products yet',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(color: scheme.onSurfaceVariant)),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => _showAddProductSheet(context, ref),
                        child: const Text('Add your first product'),
                      ),
                    ],
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: products.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final p = products[index];
                  return ListTile(
                    leading: CircleAvatar(child: Icon(Ionicons.file_tray_full_outline)),
                    title: Text(p['name'] ?? 'Product'),
                    subtitle: Text('KSh ${p['price']}'),
                    trailing: Text('Stock: ${p['stock']}'),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  void _showAddProductSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _AddProductSheet(),
    );
  }
}

class _AddProductSheet extends ConsumerStatefulWidget {
  const _AddProductSheet();

  @override
  ConsumerState<_AddProductSheet> createState() => _AddProductSheetState();
}

class _AddProductSheetState extends ConsumerState<_AddProductSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);

    final failure = await ref.read(dashboardManagementNotifierProvider.notifier).addProduct(
      name: _nameCtrl.text.trim(),
      price: double.parse(_priceCtrl.text.trim()),
      stock: int.parse(_stockCtrl.text.trim()),
      description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
    );

    if (mounted) {
      setState(() => _loading = false);
      if (failure != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message), backgroundColor: Theme.of(context).colorScheme.error),
        );
      } else {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product added successfully')),
        );
        // Refresh business detail to show new product if implemented
        final profile = ref.read(myBusinessProfileProvider).value;
        if (profile != null) {
          ref.invalidate(businessDetailProvider(profile.id));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add New Product', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Product Name', hintText: 'e.g. Organic Hair Oil'),
                validator: (v) => Validators.required(v, fieldName: 'Product name'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Price (KSh)', prefixText: 'KES '),
                      validator: Validators.price,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _stockCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Initial Stock', hintText: 'e.g. 10'),
                      validator: (v) => Validators.required(v, fieldName: 'Stock'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Description (Optional)', alignLabelWithHint: true),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Add Product'),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
