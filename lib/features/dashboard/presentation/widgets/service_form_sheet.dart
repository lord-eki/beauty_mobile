import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/image_picker_field.dart';
import '../../../discoveries/domain/entities/listing.dart';
import '../../../discoveries/presentation/providers/discovery_providers.dart';
import '../providers/dashboard_providers.dart';
import 'existing_images_editor.dart';

String? descriptionValidator(String? v) {
  final t = (v ?? '').trim();
  if (t.isEmpty) return 'Description is required';
  if (t.length < 10) return 'Add a bit more detail (at least 10 characters)';
  return null;
}

const descriptionHint =
    'One point per line, e.g.\nDeep conditioning treatment\nIncludes blow-dry and styling';

/// Add a new service, or edit an existing one when [existing] is given.
class ServiceFormSheet extends ConsumerStatefulWidget {
  const ServiceFormSheet({super.key, this.existing});

  final Listing? existing;

  @override
  ConsumerState<ServiceFormSheet> createState() => _ServiceFormSheetState();
}

class _ServiceFormSheetState extends ConsumerState<ServiceFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _nameCtrl = TextEditingController(text: widget.existing?.title);
  late final _priceCtrl = TextEditingController(
      text: widget.existing?.priceMin?.toStringAsFixed(0));
  late final _priceMaxCtrl = TextEditingController(
      text: (widget.existing?.priceMax != null &&
              widget.existing?.priceMax != widget.existing?.priceMin)
          ? widget.existing!.priceMax!.toStringAsFixed(0)
          : '');
  late final _durationCtrl = TextEditingController(
      text: widget.existing?.durationMinutes?.toString());
  late final _descCtrl =
      TextEditingController(text: widget.existing?.description);

  late String? _categoryId = widget.existing?.categoryId;
  late bool _homeService = widget.existing?.isHomeService ?? false;
  late bool _active = widget.existing?.isActive ?? true;
  late final List<String> _existingImages = [...?widget.existing?.images];
  List<String> _newPaths = [];
  bool _loading = false;

  bool get _isEdit => widget.existing != null;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _priceMaxCtrl.dispose();
    _durationCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _removeImage(int index) async {
    setState(() => _loading = true);
    final failure = await ref
        .read(dashboardManagementNotifierProvider.notifier)
        .deleteServiceImage(widget.existing!.id, index);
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

    final min = double.parse(_priceCtrl.text.trim());
    final max = double.tryParse(_priceMaxCtrl.text.trim());

    setState(() => _loading = true);
    final result =
        await ref.read(dashboardManagementNotifierProvider.notifier).saveService(
              id: widget.existing?.id,
              data: {
                'name': _nameCtrl.text.trim(),
                'category_id': _categoryId,
                'price_min': min,
                'price_max': max ?? min,
                'duration_minutes': int.tryParse(_durationCtrl.text.trim()),
                'description': _descCtrl.text.trim(),
                'is_home_service': _homeService,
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
          content: Text(_isEdit ? 'Service updated' : 'Service added')));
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
              Text(_isEdit ? 'Edit Service' : 'Add New Service',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                    labelText: 'Service Name', hintText: 'e.g. Classic Manicure'),
                validator: (v) =>
                    Validators.required(v, fieldName: 'Service name'),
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
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Price from', prefixText: 'KSh '),
                      validator: Validators.price,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _priceMaxCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Up to (optional)', prefixText: 'KSh '),
                      validator: (v) {
                        final t = (v ?? '').trim();
                        if (t.isEmpty) return null;
                        final max = double.tryParse(t);
                        final min = double.tryParse(_priceCtrl.text.trim());
                        if (max == null) return 'Enter a number';
                        if (min != null && max < min) return 'Must be ≥ price';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _durationCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Duration', suffixText: 'min'),
                validator: (v) => Validators.required(v, fieldName: 'Duration'),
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
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('I can serve at the customer\'s location'),
                value: _homeService,
                onChanged: (v) => setState(() => _homeService = v),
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
                      : Text(_isEdit ? 'Save changes' : 'Add Service'),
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