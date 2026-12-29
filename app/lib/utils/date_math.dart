import 'dart:math' as math;

import '../models/bill.dart';

/// Pure date math helpers kept separate from UI so they are easy to test thoroughly.
class DateMath {
  /// Returns a date-only [DateTime] (midnight local time).
  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Number of calendar days in [year]/[month], properly handling leap years.
  static int daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  /// Calculates the next due date for a repeating bill using [anchorDay] so
  /// dates like the 31st roll cleanly:
  ///   Jan 31 -> Feb 28 (or 29 in leap year) -> Mar 31 -> Apr 30 -> May 31.
  ///
  /// For [BillRepeat.once], returns `null`.
  static DateTime? nextDueDate({
    required DateTime currentDueDate,
    required BillRepeat repeat,
    required int anchorDay,
  }) {
    final safeAnchor = anchorDay.clamp(1, 31);
    switch (repeat) {
      case BillRepeat.once:
        return null;
      case BillRepeat.monthly:
        var nextYear = currentDueDate.year;
        var nextMonth = currentDueDate.month + 1;
        if (nextMonth > 12) {
          nextMonth = 1;
          nextYear += 1;
        }
        final day = math.min(safeAnchor, daysInMonth(nextYear, nextMonth));
        return DateTime(nextYear, nextMonth, day);
      case BillRepeat.yearly:
        final nextYear = currentDueDate.year + 1;
        final nextMonth = currentDueDate.month;
        final day = math.min(safeAnchor, daysInMonth(nextYear, nextMonth));
        return DateTime(nextYear, nextMonth, day);
    }
  }

  /// Computes the exact local reminder [DateTime] based on the bill's due date,
  /// lead time ([remindOption]), and default reminder hour/minute.
  static DateTime reminderDateTime({
    required DateTime dueDate,
    required BillRemindOption remindOption,
    required int hour,
    required int minute,
  }) {
    final targetDate =
        dateOnly(dueDate).subtract(Duration(days: remindOption.daysBefore));
    return DateTime(
      targetDate.year,
      targetDate.month,
      targetDate.day,
      hour,
      minute,
    );
  }

  /// Whole-day difference from [today] to [dueDate] (negative = overdue).
  static int daysUntilDue(DateTime dueDate, {DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    final due = dateOnly(dueDate);
    return due.difference(today).inDays;
  }

  static bool isOverdue(Bill bill, {DateTime? now}) {
    if (bill.isPaid) return false;
    return daysUntilDue(bill.dueDate, now: now) < 0;
  }

  static bool isDueInCurrentMonth(Bill bill, {DateTime? now}) {
    if (bill.isPaid) return false;
    final ref = dateOnly(now ?? DateTime.now());
    return bill.dueDate.year == ref.year && bill.dueDate.month == ref.month;
  }

  /// Human-friendly relative label for Home & Details screens.
  static String dueBadgeLabel(DateTime dueDate, {DateTime? now}) {
    final diff = daysUntilDue(dueDate, now: now);
    if (diff == 0) return 'Due today';
    if (diff == 1) return 'Due tomorrow';
    if (diff > 1) return 'In $diff days';
    final overdueDays = -diff;
    if (overdueDays == 1) return '1 day overdue';
    return '$overdueDays days overdue';
  }
}
