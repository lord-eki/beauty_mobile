import 'package:beauty_app/shared/widgets/image_picker_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/dashboard_providers.dart';
import '../../../discoveries/presentation/providers/discovery_providers.dart';
import '../../../discoveries/presentation/widgets/discovery_widgets.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/empty_state_card.dart';
import '../../../../shared/widgets/shimmer_box.dart';

class DashboardServicesScreen extends ConsumerWidget {
  const DashboardServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myProfile = ref.watch(myBusinessProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Services'),
        actions: [
          IconButton(
            icon: const Icon(Ionicons.add_circle_outline),
            onPressed: () => _showAddServiceSheet(context, ref),
          ),
        ],
      ),
      body: myProfile.when(
        loading: () => const _ServiceListSkeleton(),
        error: (err, _) =>
            Center(child: Text(err is Failure ? err.message : err.toString())),
        data: (profile) {
          final businessDetail = ref.watch(businessDetailProvider(profile.id));
          return businessDetail.when(
            loading: () => const _ServiceListSkeleton(),
            error: (err, _) => ErrorRetryWidget(
              message: err is Failure ? err.message : err.toString(),
              onRetry: () => ref.invalidate(businessDetailProvider(profile.id)),
            ),
            data: (business) {
              if (business.services.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: EmptyStateCard(
                      icon: Icons.design_services_rounded,
                      title: 'No services yet',
                      message:
                          'Services you offer will appear here for customers to book.',
                      action: TextButton(
                        onPressed: () => _showAddServiceSheet(context, ref),
                        child: const Text('Add your first service'),
                      ),
                    ),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: business.services.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return ServiceTile(
                    service: business.services[index],
                    onTap: () {
                      // Optionally show details or edit
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  void _showAddServiceSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _AddServiceSheet(),
    );
  }
}

class _ServiceListSkeleton extends StatelessWidget {
  const _ServiceListSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: const [
              ShimmerBox(width: 44, height: 44, borderRadius: 10),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(width: 130, height: 13),
                    SizedBox(height: 6),
                    ShimmerBox(width: 60, height: 11),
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

class _AddServiceSheet extends ConsumerStatefulWidget {
  const _AddServiceSheet();

  @override
  ConsumerState<_AddServiceSheet> createState() => _AddServiceSheetState();
}

class _AddServiceSheetState extends ConsumerState<_AddServiceSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String? _selectedCategoryId;
  bool _loading = false;
  List<String> _imagePaths = [];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _durationCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a category')));
      return;
    }

    setState(() => _loading = true);

    final result = await ref
        .read(dashboardManagementNotifierProvider.notifier)
        .addService(
          name: _nameCtrl.text.trim(),
          categoryId: _selectedCategoryId!,
          price: double.parse(_priceCtrl.text.trim()),
          durationMinutes: int.tryParse(_durationCtrl.text.trim()),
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
        ),
      );
      return;
    }

    Navigator.pop(context);
    if (result.failure != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Service added, but photos failed to upload: ${result.failure!.message}',
          ),
          backgroundColor: errorColor,
        ),
      );
    } else {
      messenger.showSnackBar(
        const SnackBar(content: Text('Service added successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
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
              Text(
                'Add New Service',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Service Name',
                  hintText: 'e.g. Classic Manicure',
                ),
                validator: (v) =>
                    Validators.required(v, fieldName: 'Service name'),
              ),
              const SizedBox(height: 16),
              categories.when(
                data: (list) => DropdownButtonFormField<String>(
                  initialValue: _selectedCategoryId,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: list
                      .map(
                        (c) =>
                            DropdownMenuItem(value: c.id, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedCategoryId = v),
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
                      controller: _durationCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Duration (min)',
                        suffixText: 'min',
                      ),
                      validator: (v) =>
                          Validators.required(v, fieldName: 'Duration'),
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
                      : const Text('Add Service'),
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
