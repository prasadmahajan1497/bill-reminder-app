import 'package:flutter/material.dart';

import '../controllers/bill_store.dart';
import '../models/bill.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/permission_guide_sheet.dart';

/// Clean 3-step personalized onboarding (no fake timers, no gimmicks).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.store,
  });

  final BillStore store;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _step = 0;

  final Set<String> _pickedCategories = {'Rent', 'Electricity', 'Wi-Fi'};
  TimeOfDay _pickedTime = const TimeOfDay(hour: 9, minute: 0);
  bool _permissionAsked = false;
  bool _permissionGranted = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_step < 2) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.store.completeOnboarding(
        categories: _pickedCategories.toList(),
        reminderTime: _pickedTime,
      );
    }
  }

  void _back() {
    if (_step > 0) {
      _controller.previousPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _askNotifications() async {
    final granted = await widget.store.requestNotificationPermission();
    if (!mounted) return;
    setState(() {
      _permissionAsked = true;
      _permissionGranted = granted;
    });
    if (!granted) {
      await showPermissionGuideSheet(
        context,
        onOpenSettings: widget.store.openNotificationSettings,
        onRetryRequest: _askNotifications,
      );
    }
  }

  Future<void> _pickCustomTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _pickedTime,
    );
    if (picked != null && mounted) {
      setState(() => _pickedTime = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 22),
          child: Column(
            children: [
              Row(
                children: [
                  if (_step > 0)
                    IconButton(
                      onPressed: _back,
                      icon: const Icon(Icons.arrow_back_rounded),
                      tooltip: 'Back',
                    )
                  else
                    const SizedBox(width: 48),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (i) {
                        final active = i == _step;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 8,
                          width: active ? 28 : 8,
                          decoration: BoxDecoration(
                            color: active
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outlineVariant,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (index) => setState(() => _step = index),
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _WelcomePage(),
                    _PickBillsPage(
                      selected: _pickedCategories,
                      onToggle: (name) {
                        setState(() {
                          if (_pickedCategories.contains(name)) {
                            _pickedCategories.remove(name);
                          } else {
                            _pickedCategories.add(name);
                          }
                        });
                      },
                    ),
                    _ReminderPage(
                      selectedTime: _pickedTime,
                      permissionAsked: _permissionAsked,
                      permissionGranted: _permissionGranted,
                      pickedCount: _pickedCategories.length,
                      onPickPreset: (t) => setState(() => _pickedTime = t),
                      onPickCustom: _pickCustomTime,
                      onAllowNotifications: _askNotifications,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _next,
                child: Text(
                  _step == 0
                      ? 'Get Started'
                      : (_step == 1 ? 'Continue' : 'See My Plan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.notifications_active_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'Never pay a\nlate fee again.',
            style: theme.textTheme.headlineMedium?.copyWith(height: 1.15),
          ),
          const SizedBox(height: 14),
          Text(
            'A calm, simple bill reminder made for everyday life. Add a bill in seconds and get reminded right on time.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 28),
          const _BenefitTile(
            icon: Icons.lock_rounded,
            title: '100% Private on Your Phone',
            subtitle: 'No login, no password, no server uploads.',
          ),
          const _BenefitTile(
            icon: Icons.restart_alt_rounded,
            title: 'Survives Phone Restarts',
            subtitle: 'Your reminders stay scheduled even after a reboot.',
          ),
          const _BenefitTile(
            icon: Icons.calendar_month_rounded,
            title: 'Smart 31st-of-Month Dates',
            subtitle: 'Shorter months automatically use their last day.',
          ),
        ],
      ),
    );
  }
}

class _BenefitTile extends StatelessWidget {
  const _BenefitTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: theme.colorScheme.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 14.5,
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

class _PickBillsPage extends StatelessWidget {
  const _PickBillsPage({
    required this.selected,
    required this.onToggle,
  });

  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories =
        BillCategory.defaults.where((c) => c.name != 'Other').toList();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            'Which bills do you\nwant to remember?',
            style: theme.textTheme.headlineSmall?.copyWith(height: 1.2),
          ),
          const SizedBox(height: 8),
          Text(
            'Pick as many as you like. You can always add custom bills later.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 10,
            runSpacing: 12,
            children: categories.map((cat) {
              final isSelected = selected.contains(cat.name);
              return FilterChip(
                selected: isSelected,
                onSelected: (_) => onToggle(cat.name),
                avatar: Icon(
                  cat.icon,
                  size: 20,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
                label: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  child: Text(
                    cat.name,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                showCheckmark: false,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _ReminderPage extends StatelessWidget {
  const _ReminderPage({
    required this.selectedTime,
    required this.permissionAsked,
    required this.permissionGranted,
    required this.pickedCount,
    required this.onPickPreset,
    required this.onPickCustom,
    required this.onAllowNotifications,
  });

  final TimeOfDay selectedTime;
  final bool permissionAsked;
  final bool permissionGranted;
  final int pickedCount;
  final ValueChanged<TimeOfDay> onPickPreset;
  final VoidCallback onPickCustom;
  final VoidCallback onAllowNotifications;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const presets = [
      ('Morning', TimeOfDay(hour: 9, minute: 0)),
      ('Afternoon', TimeOfDay(hour: 14, minute: 0)),
      ('Evening', TimeOfDay(hour: 19, minute: 0)),
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            'When should we\nremind you?',
            style: theme.textTheme.headlineSmall?.copyWith(height: 1.2),
          ),
          const SizedBox(height: 8),
          Text(
            'Choose your default daily time for bill alerts.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: presets.map((entry) {
              final active = entry.$2.hour == selectedTime.hour &&
                  entry.$2.minute == selectedTime.minute;
              return ChoiceChip(
                selected: active,
                onSelected: (_) => onPickPreset(entry.$2),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    '${entry.$1} (${AppFormatters.timeOfDay(entry.$2)})',
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: onPickCustom,
            icon: const Icon(Icons.schedule_rounded),
            label: Text(
              'Pick exact time (${AppFormatters.timeOfDay(selectedTime)})',
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        permissionGranted
                            ? Icons.check_circle_rounded
                            : Icons.notifications_rounded,
                        color: permissionGranted
                            ? AppTheme.paidGreen
                            : theme.colorScheme.primary,
                        size: 26,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          permissionGranted
                              ? 'Notifications Allowed'
                              : 'Allow Notifications',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    permissionGranted
                        ? 'You are all set to receive reminders at ${AppFormatters.timeOfDay(selectedTime)} for your ${pickedCount == 0 ? 'saved' : '$pickedCount selected'} bill types.'
                        : 'So your phone can show a clear alert before each bill is due. No marketing spam ever.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (!permissionGranted) ...[
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: onAllowNotifications,
                      icon: const Icon(Icons.notifications_active_rounded),
                      label: Text(
                        permissionAsked
                            ? 'Check Notification Permission'
                            : 'Allow Reminders',
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
