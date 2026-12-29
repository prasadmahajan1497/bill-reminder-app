import 'package:flutter/material.dart';

import '../controllers/bill_store.dart';
import '../models/bill.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/bill_card.dart';
import 'bill_details_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.store});

  final BillStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final paid = store.paidBills;

    // Group paid bills by Month + Year preserving newest-first order.
    final grouped = <String, List<Bill>>{};
    for (final bill in paid) {
      final date = bill.paidDate ?? bill.dueDate;
      final key = AppFormatters.monthYear(date);
      grouped.putIfAbsent(key, () => []).add(bill);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paid History'),
      ),
      body: paid.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.history_rounded,
                      size: 64,
                      color: theme.colorScheme.primary.withValues(alpha: 0.55),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'No paid bills yet',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'When you tap "Mark as Paid" on a bill, it moves safely here.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 32),
              children: grouped.entries.map((entry) {
                final monthTotal = entry.value.fold<double>(
                  0,
                  (sum, b) => sum + b.amount,
                );
                return Padding(
                  padding: const EdgeInsets.only(bottom: 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              entry.key,
                              style: theme.textTheme.titleLarge,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.paidGreen.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              '${AppFormatters.rupee(monthTotal)} paid',
                              style: const TextStyle(
                                color: AppTheme.paidGreen,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (final bill in entry.value) ...[
                        BillCard(
                          bill: bill,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => BillDetailsScreen(
                                  store: store,
                                  billId: bill.id,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }
}
