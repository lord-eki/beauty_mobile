import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';

class ServiceDetailScreen extends ConsumerWidget {
  const ServiceDetailScreen({super.key, required this.serviceId});

  final String serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: fetch service details via serviceId from a services/discovery provider.
    return Scaffold(
      appBar: AppBar(title: const Text('Service Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Service #$serviceId', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text('Description, price, and duration go here.'),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: () {
            // TODO: pass real businessId/serviceName/businessName once
            // the service detail provider gives us that data.
            AppRoutes.goToAvailability(
              context,
              serviceId: serviceId,
              businessId: '',
              serviceName: '',
              businessName: '',
            );
          },
          child: const Text('Book now'),
        ),
      ),
    );
  }
}