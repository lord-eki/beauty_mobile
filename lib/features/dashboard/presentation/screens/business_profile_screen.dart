import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons_plus/ionicons_plus.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/dashboard_error_widget.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/validators.dart';
import '../../../../features/auth/presentation/providers/auth_providers.dart';
import '../../../../shared/widgets/shimmer_box.dart';

class BusinessProfileScreen extends ConsumerWidget {
  const BusinessProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(myBusinessProfileProvider);
    final scheme  = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Profile'),
        actions: [
          profile.maybeWhen(
            data: (_) => IconButton(
              icon: const Icon(Ionicons.create_outline),
              onPressed: () => _showEditSheet(context, ref),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: profile.when(
        loading: () => ListView(
          padding: const EdgeInsets.all(20),
          children: const [
            Row(
              children: [
                ShimmerBox(width: 56, height: 56, borderRadius: 16),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(width: 160, height: 16),
                      SizedBox(height: 8),
                      ShimmerBox(width: 100, height: 12),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 28),
            ShimmerBox(height: 13),
            SizedBox(height: 10),
            ShimmerBox(height: 13),
            SizedBox(height: 10),
            ShimmerBox(width: 200, height: 13),
          ],
        ),
        error:   (err, _) => DashboardErrorWidget(
          error:    err,
          onRetry:  () => ref.invalidate(myBusinessProfileProvider),
        ),
        data: (p) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Business name + verification ─────────────────────────
            Row(children: [
              Expanded(
                child: Text(p.businessName,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700)),
              ),
              if (p.isVerified)
                Chip(
                  avatar: Icon(Ionicons.shield_half_outline,
                      size: 14, color: scheme.primary),
                  label: const Text('Verified'),
                  padding: EdgeInsets.zero,
                ),
            ]),
            const SizedBox(height: 4),
            Text(p.businessType,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant)),

            const SizedBox(height: 24),

            // ── Subscription status ──────────────────────────────────
            _SectionCard(
              title: 'Subscription',
              child: Row(
                children: [
                  Icon(
                    p.hasActiveSubscription
                        ? Ionicons.checkmark_circle_outline
                        : Ionicons.alert_circle_outline,
                    color: p.hasActiveSubscription
                        ? Colors.green[600]
                        : Colors.orange[700],
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.hasActiveSubscription
                              ? 'Active'
                              : (p.subscriptionStatus ?? 'No subscription'),
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: p.hasActiveSubscription
                                ? Colors.green[600]
                                : Colors.orange[700],
                          ),
                        ),
                        if (p.subscriptionEndDate != null)
                          Text(
                            'Expires ${_formatDate(p.subscriptionEndDate!)}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant),
                          ),
                      ],
                    ),
                  ),
                  if (!p.hasActiveSubscription)
                    ElevatedButton(
                      onPressed: () => _showSubscriptionSheet(context, ref),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text('Subscribe'),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Description ──────────────────────────────────────────
            _SectionCard(
              title: 'About',
              child: Text(
                p.description?.isNotEmpty == true
                    ? p.description!
                    : 'No description added yet.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: p.description?.isNotEmpty == true
                        ? null
                        : scheme.onSurfaceVariant),
              ),
            ),

            const SizedBox(height: 16),

            // ── Contact / social ─────────────────────────────────────
            _SectionCard(
              title: 'Contact & Social',
              child: Column(
                children: [
                  _InfoRow(
                      icon: Ionicons.logo_whatsapp,
                      label: 'WhatsApp',
                      value: p.whatsapp),
                  _InfoRow(
                      icon: Ionicons.logo_instagram,
                      label: 'Instagram',
                      value: p.instagram),
                  _InfoRow(
                      icon: Ionicons.logo_facebook,
                      label: 'Facebook',
                      value: p.facebook),
                  _InfoRow(
                      icon: Ionicons.globe_outline,
                      label: 'Website',
                      value: p.website),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Stats ─────────────────────────────────────────────────
            _SectionCard(
              title: 'Ratings',
              child: Row(
                children: [
                  Icon(Ionicons.star_outline,
                      color: Colors.amber[700], size: 22),
                  const SizedBox(width: 6),
                  Text(p.averageRating.toStringAsFixed(1),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700)),
                  Text(' · ${p.totalReviews} reviews',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant)),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Logout ────────────────────────────────────────────────
            OutlinedButton.icon(
              onPressed: () => _confirmLogout(context, ref),
              icon:  Icon(Ionicons.log_out_outline, color: scheme.error),
              label: Text('Log out',
                  style: TextStyle(color: scheme.error)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: scheme.error),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  void _showEditSheet(BuildContext context, WidgetRef ref) {
    final profile = ref.read(myBusinessProfileProvider).value;
    if (profile == null) return;
    showModalBottomSheet<void>(
      context:      context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _EditProfileSheet(
        initialName:        profile.businessName,
        initialDescription: profile.description,
        initialWhatsapp:    profile.whatsapp,
        initialInstagram:   profile.instagram,
        initialWebsite:     profile.website,
        onSave: (data) async {
          final failure = await ref.read(myBusinessProfileProvider.notifier)
              .updateBusinessProfile(
            businessName: data['name']!,
            description:  data['description'],
            whatsapp:     data['whatsapp'],
            instagram:    data['instagram'],
            website:      data['website'],
          );
          return failure;
        },
      ),
    );
  }

  void _showSubscriptionSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _SubscriptionSheet(
        onPay: (phone) async {
          final result = await ref
              .read(businessMgmtRepoProvider)
              .paySubscription(phone: phone);
          return result.failure;
        },
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will be returned to the login screen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(authNotifierProvider.notifier).logout();
            },
            style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
  }
}

// ── Edit profile bottom sheet ─────────────────────────────────────────────────

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({
    required this.initialName,
    this.initialDescription,
    this.initialWhatsapp,
    this.initialInstagram,
    this.initialWebsite,
    required this.onSave,
  });

  final String  initialName;
  final String? initialDescription;
  final String? initialWhatsapp;
  final String? initialInstagram;
  final String? initialWebsite;
  final Future<Failure?> Function(Map<String, String?>) onSave;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _waCtrl;
  late final TextEditingController _igCtrl;
  late final TextEditingController _webCtrl;
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialName);
    _descCtrl = TextEditingController(text: widget.initialDescription);
    _waCtrl   = TextEditingController(text: widget.initialWhatsapp);
    _igCtrl   = TextEditingController(text: widget.initialInstagram);
    _webCtrl  = TextEditingController(text: widget.initialWebsite);
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _descCtrl.dispose();
    _waCtrl.dispose();   _igCtrl.dispose(); _webCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final failure = await widget.onSave({
      'name':        _nameCtrl.text.trim(),
      'description': _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      'whatsapp':    _waCtrl.text.trim().isEmpty   ? null : _waCtrl.text.trim(),
      'instagram':   _igCtrl.text.trim().isEmpty   ? null : _igCtrl.text.trim(),
      'website':     _webCtrl.text.trim().isEmpty  ? null : _webCtrl.text.trim(),
    });
    setState(() => _saving = false);
    if (failure != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(failure.message),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ));
    } else if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                Text('Edit Profile',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700)),
                const Spacer(),
                IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop()),
              ]),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Business name *'),
                validator:  (v) => Validators.required(v, fieldName: 'Business name'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descCtrl,
                maxLines:   3,
                decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText:  'Tell customers what you offer...'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller:  _waCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                    labelText: 'WhatsApp number',
                    prefixIcon: Icon(Ionicons.phone_portrait_outline)),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _igCtrl,
                decoration: const InputDecoration(
                    labelText:  'Instagram handle',
                    prefixText: '@',
                    prefixIcon: Icon(Ionicons.logo_instagram)),
                validator: Validators.instagram,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _webCtrl,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                    labelText:  'Website URL',
                    prefixIcon: Icon(Ionicons.globe_outline)),
                validator: Validators.url,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                      height: 22, width: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white))
                      : const Text('Save changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Subscription payment sheet ────────────────────────────────────────────────

class _SubscriptionSheet extends ConsumerStatefulWidget {
  const _SubscriptionSheet({required this.onPay});
  final Future<Failure?> Function(String phone) onPay;

  @override
  ConsumerState<_SubscriptionSheet> createState() => _SubscriptionSheetState();
}

class _SubscriptionSheetState extends ConsumerState<_SubscriptionSheet> {
  final _phoneCtrl = TextEditingController();
  final _formKey   = GlobalKey<FormState>();
  bool _paying = false;

  /// The server's plan price (config/subscription.php); the constant is only
  /// a fallback while it loads.
  String get _price => (ref.watch(subscriptionInfoProvider).value?.monthlyPrice ??
          AppConstants.monthlyPlanAmountKes)
      .toStringAsFixed(0);

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _paying = true);
    final failure = await widget.onPay(_phoneCtrl.text.trim());
    setState(() => _paying = false);
    if (failure != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(failure.message),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ));
    } else if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('STK push sent — enter your M-Pesa PIN to complete.'),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Activate Subscription',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('KSh $_price / month — billed via M-Pesa',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant)),
              const SizedBox(height: 20),
              TextFormField(
                controller:   _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText:  'M-Pesa phone number',
                  prefixIcon: Icon(Icons.phone_outlined),
                  hintText:   '07XX XXX XXX',
                ),
                validator: Validators.phone,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _paying ? null : _pay,
                  child: _paying
                      ? const SizedBox(
                      height: 22, width: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white))
                      : Text('Pay KSh $_price via M-Pesa'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Helper widgets ────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border:       Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    this.value,
  });
  final IconData icon;
  final String   label;
  final String?  value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Icon(icon, size: 18, color: scheme.onSurfaceVariant),
        const SizedBox(width: 10),
        Text('$label: ',
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13)),
        Expanded(
          child: Text(
            value?.isNotEmpty == true ? value! : 'Not set',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: value?.isNotEmpty == true ? null : scheme.onSurfaceVariant,
              fontSize: 13,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ]),
    );
  }
}