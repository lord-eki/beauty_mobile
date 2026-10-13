import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons_plus/ionicons_plus.dart';

import '../../../../core/errors/failures.dart';
import '../../../../shared/widgets/empty_state_card.dart';
import '../../../../shared/widgets/shimmer_box.dart';
import '../../../discoveries/domain/entities/listing.dart';
import '../../../discoveries/presentation/widgets/discovery_widgets.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/listing_quota.dart';
import '../widgets/manage_card.dart';
import '../widgets/service_form_sheet.dart';

class DashboardServicesScreen extends ConsumerWidget {
  const DashboardServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final services = ref.watch(businessServicesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Services'),
        actions: [
          IconButton(
            icon: const Icon(Ionicons.add_circle_outline),
            onPressed: () async {
              if (await ensureCanAddListing(context, ref) && context.mounted) {
                _openForm(context);
              }
            },
          ),
        ],
      ),
      body: services.when(
        loading: () => const _Skeleton(),
        error: (err, _) => ErrorRetryWidget(
          message: err is Failure ? err.message : 'Could not load your services',
          onRetry: () => ref.invalidate(businessServicesProvider),
        ),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: EmptyStateCard(
                  icon: Icons.design_services_rounded,
                  title: 'No services yet',
                  message:
                      'Services you offer will appear here for customers to book.',
                  action: TextButton(
                    onPressed: () async {
              if (await ensureCanAddListing(context, ref) && context.mounted) {
                _openForm(context);
              }
            },
                    child: const Text('Add your first service'),
                  ),
                ),
              ),
            );
          }

          return Column(
            children: [
              const ListingQuotaBanner(),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () =>
                      ref.read(businessServicesProvider.notifier).refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (ctx, i) => _ServiceRow(service: list[i]),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

void _openForm(BuildContext context, {Listing? existing}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => ServiceFormSheet(existing: existing),
  );
}

class _ServiceRow extends ConsumerWidget {
  const _ServiceRow({required this.service});

  final Listing service;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ManageCard(
      images: service.images,
      title: service.title,
      priceText: service.priceLabel,
      meta: [
        if (service.durationMinutes != null) '${service.durationMinutes} min',
        if (service.categoryName != null) service.categoryName!,
        if (service.isHomeService) 'Home service',
      ].join(' · '),
      description: service.description,
      isActive: service.isActive,
      onAction: (action) async {
        final notifier = ref.read(dashboardManagementNotifierProvider.notifier);
        final messenger = ScaffoldMessenger.of(context);

        switch (action) {
          case ManageAction.edit:
            _openForm(context, existing: service);
          case ManageAction.toggleActive:
            final f = await notifier.setServiceActive(
                service.id, !service.isActive);
            messenger.showSnackBar(SnackBar(
              content: Text(f?.message ??
                  (service.isActive ? 'Service hidden' : 'Service is live')),
            ));
          case ManageAction.delete:
            if (!await confirmDelete(context, service.title)) return;
            final f = await notifier.deleteService(service.id);
            messenger.showSnackBar(
                SnackBar(content: Text(f?.message ?? 'Service deleted')));
        }
      },
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => const Card(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Row(
            children: [
              ShimmerBox(width: 84, height: 84, borderRadius: 12),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(width: 140, height: 14),
                    SizedBox(height: 8),
                    ShimmerBox(width: 80, height: 12),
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