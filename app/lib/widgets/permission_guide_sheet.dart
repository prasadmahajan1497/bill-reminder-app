import 'package:flutter/material.dart';

/// Friendly plain-English bottom sheet shown whenever notification permission
/// is denied or the user wants to make sure alarms work reliably on Android.
Future<void> showPermissionGuideSheet(
  BuildContext context, {
  required VoidCallback onOpenSettings,
  required VoidCallback onRetryRequest,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.error.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.notifications_off_rounded,
                      color: theme.colorScheme.error,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Turn on Bill Reminders',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Right now, notifications are turned off on your phone, so you will not receive alerts before bills are due.',
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              const _GuideStep(
                number: '1',
                text: 'Tap "Open Phone Settings" below.',
              ),
              const _GuideStep(
                number: '2',
                text: 'Tap "Notifications" and switch "Allow notifications" ON.',
              ),
              const _GuideStep(
                number: '3',
                text:
                    'Optional (Xiaomi, Realme, Vivo, OnePlus, Samsung): set Battery to "Unrestricted" so reminders ring on time after restarts.',
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  onOpenSettings();
                },
                icon: const Icon(Icons.settings_rounded),
                label: const Text('Open Phone Settings'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  onRetryRequest();
                },
                child: const Text('Ask Again'),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _GuideStep extends StatelessWidget {
  const _GuideStep({required this.number, required this.text});
  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: Colors.white,
            child: Text(
              number,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
