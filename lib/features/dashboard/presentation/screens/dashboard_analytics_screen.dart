import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/dashboard_providers.dart';
import '../../../../core/errors/failures.dart';
import '../../../../shared/widgets/shimmer_box.dart';

class DashboardAnalyticsScreen extends ConsumerWidget {
  const DashboardAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analytics = ref.watch(analyticsProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: analytics.when(
        loading: () => GridView.count(
          padding: const EdgeInsets.all(16),
          shrinkWrap: true,
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.4,
          children: const [
            _StatCardSkeleton(),
            _StatCardSkeleton(),
            _StatCardSkeleton(),
            _StatCardSkeleton(),
          ],
        ),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Ionicons.alert_circle_outline, size: 48, color: scheme.onSurfaceVariant),
              const SizedBox(height: 12),
              Text(err is Failure ? err.message : err.toString()),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => ref.read(analyticsProvider.notifier).refresh(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (a) => RefreshIndicator(
          onRefresh: () => ref.read(analyticsProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [
                  _StatCard(
                    label: 'Revenue (mo.)',
                    value: 'KSh ${a.totalRevenueThisMonth.toStringAsFixed(0)}',
                    delta: a.revenueGrowthPercent,
                  ),
                  _StatCard(
                    label: 'Appointments',
                    value: '${a.totalAppointmentsThisMonth}',
                  ),
                  _StatCard(
                    label: 'Orders',
                    value: '${a.totalOrdersThisMonth}',
                  ),
                  _StatCard(
                    label: 'New customers',
                    value: '${a.newCustomersThisMonth}',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (a.popularServices.isNotEmpty) ...[
                Text('Popular services',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                ...a.popularServices.map((s) => Card(
                  child: ListTile(
                    title: Text(s.serviceName),
                    subtitle: Text('${s.bookingCount} bookings'),
                    trailing: Text('KSh ${s.revenue.toStringAsFixed(0)}'),
                  ),
                )),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCardSkeleton extends StatelessWidget {
  const _StatCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            ShimmerBox(width: 64, height: 18),
            SizedBox(height: 8),
            ShimmerBox(width: 90, height: 12),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, this.delta});

  final String label;
  final String value;
  final double? delta;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
            if (delta != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    delta! >= 0 ? Ionicons.trending_up_outline : Ionicons.trending_down_outline,
                    size: 14,
                    color: delta! >= 0 ? Colors.green : scheme.error,
                  ),
                  Text(
                    '${delta!.abs().toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 12,
                      color: delta! >= 0 ? Colors.green : scheme.error,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}