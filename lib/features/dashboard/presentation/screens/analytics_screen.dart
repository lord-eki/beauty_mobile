import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/dashboard_error_widget.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analytics = ref.watch(analyticsProvider);
    final theme     = Theme.of(context);
    final scheme    = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Ionicons.refresh_circle_sharp),
            onPressed: () =>
                ref.read(analyticsProvider.notifier).refresh(),
          ),
        ],
      ),
      body: analytics.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => DashboardErrorWidget(
          error:   err,
          onRetry: () => ref.read(analyticsProvider.notifier).refresh(),
          onSubscribe: () => context.push('/profile'),
        ),
        data: (data) => RefreshIndicator(
          onRefresh: () =>
              ref.read(analyticsProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // ── Revenue ──────────────────────────────────────────────
              Text('This month',
                  style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Row(children: [
                _MetricCard(
                  label: 'Revenue',
                  value:
                  'KSh ${data.totalRevenueThisMonth.toStringAsFixed(0)}',
                  icon:   Ionicons.cash_outline,
                  color:  Colors.green[600]!,
                  growth: data.revenueGrowthPercent,
                ),
                const SizedBox(width: 12),
                _MetricCard(
                  label: 'Appointments',
                  value: '${data.totalAppointmentsThisMonth}',
                  icon:  Ionicons.calendar_outline,
                  color: scheme.primary,
                ),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                _MetricCard(
                  label: 'Orders',
                  value: '${data.totalOrdersThisMonth}',
                  icon:  Ionicons.cart_outline,
                  color: Colors.orange[700]!,
                ),
                const SizedBox(width: 12),
                _MetricCard(
                  label: 'New customers',
                  value: '${data.newCustomersThisMonth}',
                  icon:  Ionicons.person_add_outline,
                  color: Colors.blue[600]!,
                ),
              ]),
              const SizedBox(height: 24),

              // ── Rating ────────────────────────────────────────────────
              Text('Rating',
                  style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color:        theme.cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border:       Border.all(color: theme.dividerColor),
                ),
                child: Row(children: [
                  Icon(Ionicons.star_outline,
                      color: Colors.amber[700], size: 32),
                  const SizedBox(width: 12),
                  Text(
                    data.averageRating.toStringAsFixed(1),
                    style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 8),
                  Text('/ 5.0',
                      style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant)),
                ]),
              ),
              const SizedBox(height: 24),

              // ── Popular services ──────────────────────────────────────
              if (data.popularServices.isNotEmpty) ...[
                Text('Popular services',
                    style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                ...data.popularServices.map((s) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color:        theme.cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Row(children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.serviceName,
                              style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600)),
                          Text('${s.bookingCount} bookings',
                              style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant)),
                        ],
                      ),
                    ),
                    Text(
                      'KSh ${s.revenue.toStringAsFixed(0)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.green[600],
                      ),
                    ),
                  ]),
                )),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.growth,
  });

  final String   label;
  final String   value;
  final IconData icon;
  final Color    color;
  final double?  growth;

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final scheme = theme.colorScheme;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color:        theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border:       Border.all(color: theme.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(value,
                style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700, color: color)),
            Text(label,
                style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant)),
            if (growth != null) ...[
              const SizedBox(height: 4),
              Row(children: [
                Icon(
                  growth! >= 0
                      ? Ionicons.arrow_up_circle_outline
                      : Ionicons.arrow_down_circle_outline,
                  size: 12,
                  color: growth! >= 0 ? Colors.green[600] : scheme.error,
                ),
                Text(
                  '${growth!.abs().toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: growth! >= 0 ? Colors.green[600] : scheme.error,
                  ),
                ),
              ]),
            ],
          ],
        ),
      ),
    );
  }
}