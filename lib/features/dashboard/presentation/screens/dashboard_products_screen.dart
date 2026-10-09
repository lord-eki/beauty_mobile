import 'package:beauty_app/shared/widgets/image_picker_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/dashboard_providers.dart';
import '../../domain/entities/product.dart';
import '../../../discoveries/presentation/providers/discovery_providers.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/empty_state_card.dart';
import '../../../../shared/widgets/shimmer_box.dart';

class DashboardProductsScreen extends ConsumerWidget {
  const DashboardProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(businessProductsProvider);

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
      body: products.when(
        loading: () => const _ProductGridSkeleton(),
        error: (err, _) =>
            Center(child: Text(err is Failure ? err.message : err.toString())),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: EmptyStateCard(
                  icon: Icons.storefront_rounded,
                  title: 'No products yet',
                  message:
                      'Products you list will appear here for customers to shop.',
                  action: TextButton(
                    onPressed: () => _showAddProductSheet(context, ref),
                    child: const Text('Add your first product'),
                  ),
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(businessProductsProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) =>
                  _ProductTile(product: list[index]),
            ),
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

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.lavender.withValues(alpha: 0.6),
          backgroundImage: product.images.isNotEmpty
              ? NetworkImage(product.images.first)
              : null,
          child: product.images.isEmpty
              ? const Icon(
                  Ionicons.file_tray_full_outline,
                  color: AppColors.primaryDark,
                )
              : null,
        ),
        title: Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Row(
          children: [
            if (product.hasDiscount) ...[
              Text(
                'KSh ${product.price.toStringAsFixed(0)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  decoration: TextDecoration.lineThrough,
                  color: AppColors.textLight,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text('KSh ${product.effectivePrice.toStringAsFixed(0)}'),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              product.inStock
                  ? '${product.stockQuantity} in stock'
                  : 'Out of stock',
              style: theme.textTheme.bodySmall?.copyWith(
                color: product.inStock
                    ? AppColors.secondary
                    : theme.colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (!product.isActive)
              Text(
                'Inactive',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.textLight,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProductGridSkeleton extends StatelessWidget {
  const _ProductGridSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => Row(
        children: const [
          ShimmerBox(width: 40, height: 40, borderRadius: 20),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 120, height: 13),
                SizedBox(height: 6),
                ShimmerBox(width: 70, height: 11),
              ],
            ),
          ),
          ShimmerBox(width: 56, height: 11),
        ],
      ),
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
  String? _selectedCategoryId;
  bool _loading = false;
  bool _categoryError = false;
  List<String> _imagePaths = [];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final formOk = _formKey.currentState?.validate() ?? false;
    setState(() => _categoryError = _selectedCategoryId == null);
    if (!formOk || _categoryError) return;

    setState(() => _loading = true);

    final result = await ref
        .read(dashboardManagementNotifierProvider.notifier)
        .addProduct(
          name: _nameCtrl.text.trim(),
          categoryId: _selectedCategoryId!,
          price: double.parse(_priceCtrl.text.trim()),
          stock: int.parse(_stockCtrl.text.trim()),
          description: _descCtrl.text.trim().isEmpty
              ? null
              : _descCtrl.text.trim(),
          imagePaths: _imagePaths,
        );

    if (!mounted) return;
    setState(() => _loading = false);
    final messenger = ScaffoldMessenger.of(context);
    final errorColor = Theme.of(context).colorScheme.error;

    if (!result.created) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(result.failure!.message),
          backgroundColor: errorColor,
          duration: const Duration(seconds: 8),
        ),
      );
      return;
    }

    Navigator.pop(context);
    if (result.failure != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Product added, but photos failed to upload: ${result.failure!.message}',
          ),
          backgroundColor: errorColor,
          duration: const Duration(seconds: 8),
        ),
      );
    } else {
      messenger.showSnackBar(
        const SnackBar(content: Text('Product added successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = ref.watch(categoriesProvider);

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
              Text(
                'Add New Product',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Product Name',
                  hintText: 'e.g. Organic Hair Oil',
                ),
                validator: (v) =>
                    Validators.required(v, fieldName: 'Product name'),
              ),
              const SizedBox(height: 16),
              categories.when(
                data: (list) => DropdownButtonFormField<String>(
                  initialValue: _selectedCategoryId,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    errorText: _categoryError
                        ? 'Please select a category'
                        : null,
                  ),
                  items: list
                      .map(
                        (c) =>
                            DropdownMenuItem(value: c.id, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: (v) => setState(() {
                    _selectedCategoryId = v;
                    _categoryError = false;
                  }),
                ),
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => const Text('Error loading categories'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Price (KSh)',
                        prefixText: 'KES ',
                      ),
                      validator: Validators.price,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _stockCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Initial Stock',
                        hintText: 'e.g. 10',
                      ),
                      validator: (v) =>
                          Validators.required(v, fieldName: 'Stock'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description (Optional)',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 20),
              ImagePickerField(
                paths: _imagePaths,
                enabled: !_loading,
                onChanged: (v) => setState(() => _imagePaths = v),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Add Product'),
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