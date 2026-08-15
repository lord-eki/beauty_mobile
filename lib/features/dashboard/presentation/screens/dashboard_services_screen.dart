import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/dashboard_providers.dart';
import '../../../discoveries/presentation/providers/discovery_providers.dart';
import '../../../discoveries/presentation/widgets/discovery_widgets.dart';
import '../../../../core/errors/failures.dart';

class DashboardServicesScreen extends ConsumerWidget {
  const DashboardServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final myProfile = ref.watch(myBusinessProfileProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Services'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add service (not available yet)',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Adding services from the app is coming soon — '
                        'the create-service API isn\'t live yet.',
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: myProfile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Text(err is Failure ? err.message : err.toString()),
        ),
        data: (profile) {
          final businessDetail = ref.watch(businessDetailProvider(profile.id));
          return businessDetail.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => ErrorRetryWidget(
              message: err is Failure ? err.message : err.toString(),
              onRetry: () => ref.invalidate(businessDetailProvider(profile.id)),
            ),
            data: (business) {
              if (business.services.isEmpty) {
                return Center(
                  child: Text('No services yet',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                );
              }
              return ListView(
                children: business.services
                    .map((s) => ServiceTile(
                  service: s,
                  onTap: () {},
                ))
                    .toList(),
              );
            },
          );
        },
      ),
    );
  }
}