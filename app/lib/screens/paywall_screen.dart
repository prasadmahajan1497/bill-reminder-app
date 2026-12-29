import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/billing_config.dart';
import '../controllers/bill_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Honest hard Lifetime Paywall (one-time payment, zero fake urgency timers).
///
/// While [BillingConfig.revenueCatAndroidApiKey] is empty, clearly displays
/// "Preview Mode" so the founder can test unlocking with zero charge.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({
    super.key,
    required this.store,
  });

  final BillStore store;

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  bool _busy = false;

  Future<void> _unlock() async {
    setState(() => _busy = true);
    final res = await widget.store.purchaseLifetime();
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res.message)),
    );
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    final res = await widget.store.restorePurchases();
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res.message)),
    );
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLive = widget.store.billing.isLiveConfigured;
    final price = widget.store.billing.displayLifetimePrice;
    final selected = widget.store.settings.selectedCategories;
    final reminderTime =
        AppFormatters.timeOfDay(widget.store.settings.defaultReminderTime);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isLive)
                        Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.science_rounded,
                                size: 18,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Preview Mode — no real payment until Play Store is linked',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      Text(
                        'Your bill setup\nis ready.',
                        style: theme.textTheme.headlineMedium
                            ?.copyWith(height: 1.15),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        selected.isEmpty
                            ? 'Daily alerts set for $reminderTime. Unlock full lifetime access with one simple payment.'
                            : 'Tracking ${selected.take(3).join(', ')}${selected.length > 3 ? ' & more' : ''} with alerts at $reminderTime.',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Card(
                        color: AppTheme.primaryBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: const Text(
                                  'ONE-TIME PAYMENT • NO SUBSCRIPTION',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    price,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 42,
                                      fontWeight: FontWeight.w900,
                                      height: 1,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Padding(
                                    padding: EdgeInsets.only(bottom: 6),
                                    child: Text(
                                      'for lifetime access',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Pay once using UPI, card, or Google Play balance. No auto-renewals, ever.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14.5,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      const _PaywallFeature('Unlimited bills & monthly history'),
                      const _PaywallFeature(
                        'Repeating bills with smart 31st-of-month dates',
                      ),
                      const _PaywallFeature(
                        'Offline alerts that survive phone restarts',
                      ),
                      const _PaywallFeature(
                        'Private on-phone storage (zero login required)',
                      ),
                      const _PaywallFeature('Clean light & dark mode'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy ? null : _unlock,
                child: _busy
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        isLive
                            ? 'Unlock Lifetime — $price'
                            : 'Unlock Lifetime (Preview — Free)',
                      ),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: _busy ? null : _restore,
                child: const Text('Restore Purchase'),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 16,
                children: [
                  TextButton(
                    onPressed: () => _openUrl(BillingConfig.privacyPolicyUrl),
                    child: const Text('Privacy Policy'),
                  ),
                  TextButton(
                    onPressed: () => _openUrl(BillingConfig.termsOfUseUrl),
                    child: const Text('Terms of Use'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaywallFeature extends StatelessWidget {
  const _PaywallFeature(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: AppTheme.paidGreen,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
