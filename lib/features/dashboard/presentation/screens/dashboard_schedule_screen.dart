import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/dashboard_providers.dart';
import '../../domain/entities/business_profile.dart';
import '../../../../core/errors/failures.dart';
import '../../../../shared/widgets/shimmer_box.dart';

class DashboardScheduleScreen extends ConsumerStatefulWidget {
  const DashboardScheduleScreen({super.key});

  @override
  ConsumerState<DashboardScheduleScreen> createState() =>
      _DashboardScheduleScreenState();
}

class _DashboardScheduleScreenState
    extends ConsumerState<DashboardScheduleScreen> {
  List<ServiceAvailability>? _draft;
  bool _saving = false;

  List<ServiceAvailability> _defaultWeek() => List.generate(
    7,
        (day) => ServiceAvailability(
      businessProfileId: '',
      dayOfWeek: day,
      startTime: '09:00',
      endTime: '17:00',
      isAvailable: day != 0, // Sunday off by default
    ),
  );

  @override
  Widget build(BuildContext context) {
    final schedule = ref.watch(scheduleProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule'),
        actions: [
          if (_draft != null)
            TextButton(
              onPressed: _saving ? null : () => _save(context),
              child: _saving
                  ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text('Save'),
            ),
        ],
      ),
      body: schedule.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 7,
          separatorBuilder: (_, _) => const SizedBox(height: 4),
          itemBuilder: (_, _) => const Card(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShimmerBox(width: 70, height: 13),
                        SizedBox(height: 6),
                        ShimmerBox(width: 100, height: 11),
                      ],
                    ),
                  ),
                  ShimmerBox(width: 40, height: 22, borderRadius: 11),
                ],
              ),
            ),
          ),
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
                onPressed: () => ref.invalidate(scheduleProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (loaded) {
          final days = _draft ?? (loaded.isNotEmpty ? loaded : _defaultWeek());
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: days.length,
            separatorBuilder: (_, _) => const SizedBox(height: 4),
            itemBuilder: (context, index) {
              final d = days[index];
              return Card(
                child: SwitchListTile(
                  title: Text(d.dayName),
                  subtitle: d.isAvailable
                      ? Text('${d.startTime} – ${d.endTime}')
                      : const Text('Closed'),
                  value: d.isAvailable,
                  onChanged: (v) {
                    setState(() {
                      final list = List<ServiceAvailability>.from(days);
                      list[index] = ServiceAvailability(
                        id: d.id,
                        businessProfileId: d.businessProfileId,
                        dayOfWeek: d.dayOfWeek,
                        startTime: d.startTime,
                        endTime: d.endTime,
                        isAvailable: v,
                      );
                      _draft = list;
                    });
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _save(BuildContext context) async {
    final draft = _draft;
    if (draft == null) return;
    setState(() => _saving = true);
    final failure = await ref.read(scheduleProvider.notifier).save(draft);
    setState(() {
      _saving = false;
      if (failure == null) _draft = null;
    });
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(failure?.message ?? 'Schedule updated'),
        backgroundColor:
        failure != null ? Theme.of(context).colorScheme.error : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}