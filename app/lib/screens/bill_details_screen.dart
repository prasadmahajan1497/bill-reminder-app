import 'package:flutter/material.dart';

import '../controllers/bill_store.dart';
import '../models/bill.dart';
import '../theme/app_theme.dart';
import '../utils/date_math.dart';
import '../utils/formatters.dart';
import 'add_edit_bill_screen.dart';

class BillDetailsScreen extends StatelessWidget {
  const BillDetailsScreen({
    super.key,
    required this.store,
    required this.billId,
  });

  final BillStore store;
  final String billId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final bill = store.findById(billId);
        if (bill == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Bill Details')),
            body: const Center(
              child: Text('This bill was removed.'),
            ),
          );
        }

        final theme = Theme.of(context);
        final overdue = DateMath.isOverdue(bill);
        final statusColor = bill.isPaid
            ? AppTheme.paidGreen
            : (overdue ? theme.colorScheme.error : theme.colorScheme.primary);
        final statusLabel = bill.isPaid
            ? 'Paid on ${bill.paidDate != null ? AppFormatters.shortDate(bill.paidDate!) : ''}'.trim()
            : DateMath.dueBadgeLabel(bill.dueDate);
        final remindTime =
            AppFormatters.timeOfDay(store.settings.defaultReminderTime);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Bill Details'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              BillCategory.iconFor(bill.category),
                              color: statusColor,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  bill.name,
                                  style: theme.textTheme.headlineSmall,
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    statusLabel,
                                    style: TextStyle(
                                      color: statusColor,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Text(
                        AppFormatters.rupee(bill.amount),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontSize: 38,
                          color: overdue
                              ? theme.colorScheme.error
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      _InfoRow(
                        icon: Icons.calendar_today_rounded,
                        label: 'Due Date',
                        value: AppFormatters.shortDate(bill.dueDate),
                      ),
                      const Divider(height: 24),
                      _InfoRow(
                        icon: Icons.category_rounded,
                        label: 'Category',
                        value: bill.category,
                      ),
                      const Divider(height: 24),
                      _InfoRow(
                        icon: Icons.repeat_rounded,
                        label: 'Repeat',
                        value: bill.repeat == BillRepeat.monthly &&
                                bill.anchorDay >= 29
                            ? 'Monthly (prefers day ${bill.anchorDay})'
                            : bill.repeat.label,
                      ),
                      const Divider(height: 24),
                      _InfoRow(
                        icon: Icons.notifications_rounded,
                        label: 'Reminder',
                        value: '${bill.remindOption.label} at $remindTime',
                      ),
                      if (bill.note.trim().isNotEmpty) ...[
                        const Divider(height: 24),
                        _InfoRow(
                          icon: Icons.notes_rounded,
                          label: 'Note',
                          value: bill.note,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (!bill.isPaid) ...[
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.paidGreen,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    final spawned = await store.markAsPaid(bill.id);
                    if (!context.mounted) return;
                    Navigator.of(context).pop();
                    final msg = spawned != null
                        ? 'Marked as paid! Next bill created for ${AppFormatters.shortDate(spawned.dueDate)}.'
                        : 'Marked as paid & moved to History.';
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(msg)),
                    );
                  },
                  icon: const Icon(Icons.check_circle_rounded),
                  label: const Text('Mark as Paid'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AddEditBillScreen(
                          store: store,
                          existingBill: bill,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_rounded),
                  label: const Text('Edit Bill'),
                ),
                const SizedBox(height: 12),
              ],
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                  side: BorderSide(
                    color: theme.colorScheme.error.withValues(alpha: 0.45),
                  ),
                ),
                onPressed: () => _confirmDelete(context, bill),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Delete Bill'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Bill bill) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this bill?'),
        content: Text(
          'This removes "${bill.name}" and cancels its reminder.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.overdueRed,
              minimumSize: const Size(96, 44),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await store.deleteBill(bill.id);
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bill deleted.')),
        );
      }
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
