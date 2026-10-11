import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/image_picker_field.dart';
import '../../../discoveries/presentation/providers/discovery_providers.dart';
import '../../domain/entities/product.dart';
import '../providers/dashboard_providers.dart';
import 'existing_images_editor.dart';
import 'service_form_sheet.dart' show descriptionValidator, descriptionHint;

/// Add a new product, or edit an existing one when [existing] is given.
class ProductFormSheet extends ConsumerStatefulWidget {
  const ProductFormSheet({super.key, this.existing});

  final Product? existing;

  @override
  ConsumerState<ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends ConsumerState<ProductFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _nameCtrl = TextEditingController(text: widget.existing?.name);
  late final _brandCtrl = TextEditingController(text: widget.existing?.brand);
  late final _priceCtrl = TextEditingController(
      text: widget.existing?.price.toStringAsFixed(0));
  late final _discountCtrl = TextEditingController(
      text: widget.existing?.discountedPrice?.toStringAsFixed(0));
  late final _stockCtrl = TextEditingController(
      text: widget.existing?.stockQuantity.toString());
  late final _skuCtrl = TextEditingController(text: widget.existing?.sku);
  late final _descCtrl =
      TextEditingController(text: widget.existing?.description);

  late String? _categoryId = widget.existing?.categoryId;
  late bool _active = widget.existing?.isActive ?? true;
  late final List<String> _existingImages = [...?widget.existing?.images];
  List<String> _newPaths = [];
  bool _loading = false;

  bool get _isEdit => widget.existing != null;

  @override
  void dispose() {
    for (final c in [
      _nameCtrl, _brandCtrl, _priceCtrl, _discountCtrl, _stockCtrl, _skuCtrl, _descCtrl
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _removeImage(int index) async {
    setState(() => _loading = true);
    final failure = await ref
        .read(dashboardManagementNotifierProvider.notifier)
        .deleteProductImage(widget.existing!.id, index);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (failure == null) _existingImages.removeAt(index);
    });
    if (failure != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_categoryId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please select a category')));
      return;
    }

    setState(() => _loading = true);
    final discount = double.tryParse(_discountCtrl.text.trim());
    final result =
        await ref.read(dashboardManagementNotifierProvider.notifier).saveProduct(
              id: widget.existing?.id,
              data: {
                'name': _nameCtrl.text.trim(),
                'category_id': _categoryId,
                'brand': _brandCtrl.text.trim().isEmpty ? null : _brandCtrl.text.trim(),
                'price': double.parse(_priceCtrl.text.trim()),
                'discounted_price': discount,
                'stock_quantity': int.parse(_stockCtrl.text.trim()),
                'sku': _skuCtrl.text.trim().isEmpty ? null : _skuCtrl.text.trim(),
                'description': _descCtrl.text.trim(),
                'is_active': _active,
              },
              newImagePaths: _newPaths,
            );

    if (!mounted) return;
    setState(() => _loading = false);
    final messenger = ScaffoldMessenger.of(context);
    final errorColor = Theme.of(context).colorScheme.error;

    if (!result.created) {
      messenger.showSnackBar(SnackBar(
        content: Text(result.failure!.message),
        backgroundColor: errorColor,
        duration: const Duration(seconds: 8),
      ));
      return;
    }

    Navigator.pop(context);
    if (result.failure != null) {
      messenger.showSnackBar(SnackBar(
        content: Text(
            'Saved, but photos failed to upload: ${result.failure!.message}'),
        backgroundColor: errorColor,
        duration: const Duration(seconds: 8),
      ));
    } else {
      messenger.showSnackBar(SnackBar(
          content: Text(_isEdit ? 'Product updated' : 'Product added')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final theme = Theme.of(context);
    final room = 5 - _existingImages.length;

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
              Text(_isEdit ? 'Edit Product' : 'Add New Product',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Product Name'),
                validator: (v) =>
                    Validators.required(v, fieldName: 'Product name'),
              ),
              const SizedBox(height: 16),
              categories.when(
                data: (list) => DropdownButtonFormField<String>(
                  initialValue: list.any((c) => c.id == _categoryId)
                      ? _categoryId
                      : null,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: list
                      .map((c) =>
                          DropdownMenuItem(value: c.id, child: Text(c.name)))
                      .toList(),
                  onChanged: (v) => setState(() => _categoryId = v),
                ),
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => const Text('Error loading categories'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _brandCtrl,
                decoration:
                    const InputDecoration(labelText: 'Brand (optional)'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Price', prefixText: 'KSh '),
                      validator: Validators.price,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _discountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Offer price', prefixText: 'KSh '),
                      validator: (v) {
                        final t = (v ?? '').trim();
                        if (t.isEmpty) return null;
                        final d = double.tryParse(t);
                        final p = double.tryParse(_priceCtrl.text.trim());
                        if (d == null) return 'Enter a number';
                        if (p != null && d >= p) return 'Must be below price';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _stockCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Stock'),
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        if (n == null || n < 0) return 'Enter stock';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _skuCtrl,
                      decoration:
                          const InputDecoration(labelText: 'SKU (optional)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descCtrl,
                minLines: 4,
                maxLines: 8,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Description (required)',
                  helperText: 'Write each point on a new line',
                  hintText: descriptionHint,
                  alignLabelWithHint: true,
                ),
                validator: descriptionValidator,
              ),
              if (_isEdit)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Visible to customers'),
                  value: _active,
                  onChanged: (v) => setState(() => _active = v),
                ),
              const SizedBox(height: 12),
              if (_isEdit)
                ExistingImagesEditor(
                  images: _existingImages,
                  enabled: !_loading,
                  onRemove: _removeImage,
                ),
              if (room > 0)
                ImagePickerField(
                  paths: _newPaths,
                  maxImages: room,
                  enabled: !_loading,
                  onChanged: (v) => setState(() => _newPaths = v),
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
                              strokeWidth: 2, color: Colors.white))
                      : Text(_isEdit ? 'Save changes' : 'Add Product'),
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