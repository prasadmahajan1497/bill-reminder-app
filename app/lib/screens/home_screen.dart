import 'package:flutter/material.dart';

import '../controllers/bill_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/bill_card.dart';
import '../widgets/permission_guide_sheet.dart';
import 'add_edit_bill_screen.dart';
import 'bill_details_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final BillStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final overdue = store.overdueBills;
    final upcoming = store.upcomingBills;
    final totalDue = store.totalDueThisMonth;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bill Reminder'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 100),
        children: [
          // Main monthly summary card
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Due in ${AppFormatters.monthYear(DateTime.now())}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppFormatters.rupee(totalDue),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    _SummaryPill(
                      label: '${overdue.length} Overdue',
                      color: overdue.isNotEmpty
                          ? const Color(0xFFFEE4E2)
                          : Colors.white.withValues(alpha: 0.18),
                      textColor: overdue.isNotEmpty
                          ? AppTheme.overdueRed
                          : Colors.white,
                    ),
                    _SummaryPill(
                      label: '${upcoming.length} Upcoming',
                      color: Colors.white.withValues(alpha: 0.18),
                      textColor: Colors.white,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Friendly banner when notification permission is denied
          if (!store.notificationsEnabled) ...[
            const SizedBox(height: 16),
            Card(
              color: theme.colorScheme.error.withValues(alpha: 0.08),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: theme.colorScheme.error.withValues(alpha: 0.35),
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => showPermissionGuideSheet(
                  context,
                  onOpenSettings: store.openNotificationSettings,
                  onRetryRequest: store.requestNotificationPermission,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(
                        Icons.notifications_off_rounded,
                        color: theme.colorScheme.error,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Reminders are OFF. Tap here to turn them on.',
                          style: TextStyle(
                            color: theme.colorScheme.error,
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: theme.colorScheme.error,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],

          if (overdue.isEmpty && upcoming.isEmpty) ...[
            const SizedBox(height: 48),
            Icon(
              Icons.check_circle_outline_rounded,
              size: 64,
              color: theme.colorScheme.primary.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 14),
            Text(
              'All caught up!',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              'Tap the + button below to add your next bill.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],

          if (overdue.isNotEmpty) ...[
            const SizedBox(height: 24),
            Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: theme.colorScheme.error,
                  size: 22,
                ),
                const SizedBox(width: 6),
                Text(
                  'Overdue Bills',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final bill in overdue) ...[
              BillCard(
                bill: bill,
                onTap: () => _openDetails(context, bill.id),
              ),
              const SizedBox(height: 10),
            ],
          ],

          if (upcoming.isNotEmpty) ...[
            const SizedBox(height: 22),
            Text('Upcoming Bills', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            for (final bill in upcoming) ...[
              BillCard(
                bill: bill,
                onTap: () => _openDetails(context, bill.id),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AddEditBillScreen(store: store),
            ),
          );
        },
        icon: const Icon(Icons.add_rounded, size: 26),
        label: const Text(
          'Add Bill',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  void _openDetails(BuildContext context, String billId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BillDetailsScreen(store: store, billId: billId),
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
    required this.label,
    required this.color,
    required this.textColor,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 13.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
