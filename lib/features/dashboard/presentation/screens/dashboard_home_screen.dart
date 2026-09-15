import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/dashboard_providers.dart';
import '../../../appointments/presentation/providers/appointment_providers.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../../../orders/presentation/providers/order_providers.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../features/auth/presentation/providers/auth_providers.dart';
import '../../../../shared/widgets/email_verification_banner.dart';
import '../../../../shared/widgets/empty_state_card.dart';
import '../../../../shared/widgets/phone_verification_banner.dart';
import '../../../../shared/widgets/shimmer_box.dart';

class DashboardHomeScreen extends ConsumerWidget {
  const DashboardHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final profile = ref.watch(myBusinessProfileProvider);
    final todayCount = ref.watch(todayAppointmentsCountProvider);
    final pendingOrders = ref.watch(pendingOrdersCountProvider);
    final unreadMessages = ref.watch(unreadMessagesCountProvider);
    final monthlyRevenue = ref.watch(monthlyRevenueProvider);
    final appointments = ref.watch(businessAppointmentsProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    bool stillLoading(AsyncValue value) => value.isLoading && !value.hasValue;
    final statsLoading =
        stillLoading(appointments) ||
        stillLoading(ref.watch(businessOrdersProvider)) ||
        stillLoading(ref.watch(conversationsProvider)) ||
        stillLoading(ref.watch(analyticsProvider));

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(myBusinessProfileProvider);
            ref.invalidate(analyticsProvider);
            await ref.read(businessAppointmentsProvider.notifier).refresh();
          },
          child: CustomScrollView(
            slivers: [
              // ── Header ────────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Good ${_greeting()}, ${user?.firstName ?? ''}',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            profile.maybeWhen(
                              data: (p) => Text(
                                p.businessName,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.primary,
                                ),
                              ),
                              orElse: () => const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      ),
                      // Subscription warning badge
                      profile.maybeWhen(
                        data: (p) => p.isSubscriptionExpiringSoon
                            ? _WarningBadge(
                                label: 'Sub expiring soon',
                                onTap: () =>
                                    context.push(AppRoutes.subscription),
                              )
                            : const SizedBox.shrink(),
                        orElse: () => const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Verification reminders ───────────────────────────────────
              const SliverToBoxAdapter(child: PhoneVerificationBanner()),
              const SliverToBoxAdapter(child: EmailVerificationBanner()),

              // ── Stat cards ────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Overview',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (statsLoading)
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.5,
                          children: const [
                            _StatCardSkeleton(),
                            _StatCardSkeleton(),
                            _StatCardSkeleton(),
                            _StatCardSkeleton(),
                          ],
                        )
                      else
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.5,
                          children: [
                            _StatCard(
                              label: "Today's bookings",
                              value: '$todayCount',
                              icon: Ionicons.calendar_outline,
                              color: scheme.primary,
                              onTap: () =>
                                  context.go(AppRoutes.dashboardSchedule),
                            ),
                            _StatCard(
                              label: 'Pending orders',
                              value: '$pendingOrders',
                              icon: Ionicons.cart_outline,
                              color: const Color(0xFFC97E1D),
                              onTap: () =>
                                  context.go(AppRoutes.dashboardOrders),
                            ),
                            _StatCard(
                              label: 'Unread messages',
                              value: '$unreadMessages',
                              icon: Ionicons.chatbox_ellipses_outline,
                              color: AppColors.secondary,
                              onTap: () => context.go(AppRoutes.inbox),
                            ),
                            _StatCard(
                              label: 'Revenue this month',
                              value: 'KSh ${monthlyRevenue.toStringAsFixed(0)}',
                              icon: Ionicons.analytics_outline,
                              color: const Color(0xFFB85C6B),
                              onTap: () =>
                                  context.go(AppRoutes.dashboardAnalytics),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),

              // ── Quick actions ─────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                  child: Text(
                    "Quick actions",
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      _ActionChip(
                        label: 'Add service',
                        icon: Ionicons.add_circle_outline,
                        onTap: () => context.go(AppRoutes.dashboardServices),
                      ),
                      const SizedBox(width: 10),
                      _ActionChip(
                        label: 'Add product',
                        icon: Ionicons.bag_add_outline,
                        onTap: () => context.go(AppRoutes.dashboardProducts),
                      ),
                      const SizedBox(width: 10),
                      _ActionChip(
                        label: 'Set schedule',
                        icon: Ionicons.hourglass_outline,
                        onTap: () => context.go(AppRoutes.dashboardSchedule),
                      ),
                      const SizedBox(width: 10),
                      _ActionChip(
                        label: 'Analytics',
                        icon: Ionicons.stats_chart_outline,
                        onTap: () => context.go(AppRoutes.dashboardAnalytics),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Today's appointments ───────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                  child: Text(
                    "Today's appointments ($todayCount)",
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              appointments.when(
                loading: () => const SliverToBoxAdapter(
                  child: Column(
                    children: [
                      _AppointmentRowSkeleton(),
                      _AppointmentRowSkeleton(),
                    ],
                  ),
                ),
                error: (err, _) => SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      err.toString(),
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ),
                data: (list) {
                  final today = DateTime.now();
                  final todayList =
                      list
                          .where(
                            (a) =>
                                a.appointmentDate.year == today.year &&
                                a.appointmentDate.month == today.month &&
                                a.appointmentDate.day == today.day,
                          )
                          .toList()
                        ..sort((a, b) => a.startTime.compareTo(b.startTime));

                  if (todayList.isEmpty) {
                    return SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        child: const EmptyStateCard(
                          icon: Icons.calendar_month_rounded,
                          title: 'No bookings today',
                          message:
                              'New appointments will show up here as clients book you.',
                        ),
                      ),
                    );
                  }

                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => _AppointmentRow(
                        appointment: todayList[i],
                        onStatusUpdate: (status) => ref
                            .read(businessAppointmentsProvider.notifier)
                            .updateStatus(
                              appointmentId: todayList[i].id,
                              status: status,
                            ),
                      ),
                      childCount: todayList.length,
                    ),
                  );
                },
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'morning';
    if (h < 17) return 'afternoon';
    return 'evening';
  }
}

// ── Widgets ────────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 22),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCardSkeleton extends StatelessWidget {
  const _StatCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ShimmerBox(width: 22, height: 22, borderRadius: 7),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerBox(width: 48, height: 18),
              SizedBox(height: 6),
              ShimmerBox(width: 84, height: 11),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: scheme.onPrimaryContainer),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WarningBadge extends StatelessWidget {
  const _WarningBadge({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.orange[50],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.orange.shade300),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Ionicons.alert_circle_outline,
              size: 14,
              color: Colors.orange[700],
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: Colors.orange[700],
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppointmentRow extends StatelessWidget {
  const _AppointmentRow({
    required this.appointment,
    required this.onStatusUpdate,
  });

  final dynamic appointment;
  final Future<dynamic> Function(dynamic status) onStatusUpdate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          // Time column
          Column(
            children: [
              Text(
                appointment.startTime,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.primary,
                ),
              ),
              Text(
                appointment.endTime,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          const VerticalDivider(width: 1),
          const SizedBox(width: 14),
          // Service + customer
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appointment.serviceName,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (appointment.staffName != null)
                  Text(
                    appointment.staffName!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          // Status chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              appointment.status.label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppointmentRowSkeleton extends StatelessWidget {
  const _AppointmentRowSkeleton();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
      ),
      child: const Row(
        children: [
          ShimmerBox(width: 34, height: 30, borderRadius: 6),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 110, height: 13),
                SizedBox(height: 6),
                ShimmerBox(width: 70, height: 11),
              ],
            ),
          ),
          ShimmerBox(width: 56, height: 20, borderRadius: 10),
        ],
      ),
    );
  }
}
