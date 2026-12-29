import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/billing_config.dart';
import '../controllers/bill_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/permission_guide_sheet.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.store});

  final BillStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = store.settings;
    final reminderTimeText =
        AppFormatters.timeOfDay(settings.defaultReminderTime);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 36),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  leading: Icon(
                    Icons.schedule_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: const Text(
                    'Default Reminder Time',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  subtitle: Text(
                    'Currently $reminderTimeText for all upcoming bills',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: settings.defaultReminderTime,
                    );
                    if (picked != null) {
                      await store.setDefaultReminderTime(picked);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Reminders updated to ${AppFormatters.timeOfDay(picked)}.',
                            ),
                          ),
                        );
                      }
                    }
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                  secondary: Icon(
                    Icons.dark_mode_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: const Text(
                    'Dark Mode',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  subtitle: const Text('Easier on the eyes at night'),
                  value: settings.darkMode,
                  onChanged: store.setDarkMode,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  leading: Icon(
                    store.notificationsEnabled
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_off_rounded,
                    color: store.notificationsEnabled
                        ? AppTheme.paidGreen
                        : theme.colorScheme.error,
                  ),
                  title: Text(
                    store.notificationsEnabled
                        ? 'Notifications Are On'
                        : 'Notifications Are Off',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    store.notificationsEnabled
                        ? 'Tap for reliability tips after phone restarts'
                        : 'Tap to see how to turn reminders back on',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showPermissionGuideSheet(
                    context,
                    onOpenSettings: store.openNotificationSettings,
                    onRetryRequest: store.requestNotificationPermission,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  leading: Icon(
                    Icons.send_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: const Text(
                    'Send Test Notification',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  subtitle: const Text(
                    'Check how bill alerts look on your Android phone',
                  ),
                  onTap: () async {
                    await store.sendTestNotification();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Test alert sent (on Android phones; Web preview skips OS notifications).',
                          ),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  leading: const Icon(
                    Icons.verified_rounded,
                    color: AppTheme.paidGreen,
                  ),
                  title: Text(
                    settings.hasLifetimeAccess
                        ? 'Lifetime Access Active'
                        : 'Free Preview',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    store.billing.isLiveConfigured
                        ? 'Connected to Google Play Billing via RevenueCat'
                        : 'Preview Mode — add RevenueCat key before Play Store upload',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  leading: Icon(
                    Icons.restore_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: const Text(
                    'Restore Purchase',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  onTap: () async {
                    final res = await store.restorePurchases();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(res.message)),
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  leading: Icon(
                    Icons.replay_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  title: const Text(
                    'Replay Onboarding & Paywall',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  subtitle: const Text('Handy while reviewing the first-run flow'),
                  onTap: () => store.resetSampleOnboardingForPreview(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.privacy_tip_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: const Text('Privacy Policy'),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => launchUrl(
                    Uri.parse(BillingConfig.privacyPolicyUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.description_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: const Text('Terms of Use'),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => launchUrl(
                    Uri.parse(BillingConfig.termsOfUseUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
