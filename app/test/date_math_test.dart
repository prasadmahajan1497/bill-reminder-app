import 'package:bill_reminder/models/bill.dart';
import 'package:bill_reminder/utils/date_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DateMath — 31st & leap-year repeating rules', () {
    test('Monthly bill anchored to 31st rolls cleanly through non-leap year', () {
      final jan31 = DateTime(2026, 1, 31);

      final feb = DateMath.nextDueDate(
        currentDueDate: jan31,
        repeat: BillRepeat.monthly,
        anchorDay: 31,
      );
      expect(feb, DateTime(2026, 2, 28));

      final mar = DateMath.nextDueDate(
        currentDueDate: feb!,
        repeat: BillRepeat.monthly,
        anchorDay: 31,
      );
      expect(mar, DateTime(2026, 3, 31));

      final apr = DateMath.nextDueDate(
        currentDueDate: mar!,
        repeat: BillRepeat.monthly,
        anchorDay: 31,
      );
      expect(apr, DateTime(2026, 4, 30));

      final may = DateMath.nextDueDate(
        currentDueDate: apr!,
        repeat: BillRepeat.monthly,
        anchorDay: 31,
      );
      expect(may, DateTime(2026, 5, 31));
    });

    test('Monthly bill anchored to 31st uses Feb 29 in leap year 2028', () {
      final feb2028 = DateMath.nextDueDate(
        currentDueDate: DateTime(2028, 1, 31),
        repeat: BillRepeat.monthly,
        anchorDay: 31,
      );
      expect(feb2028, DateTime(2028, 2, 29));
    });

    test('Monthly Dec -> Jan rolls year forward', () {
      final next = DateMath.nextDueDate(
        currentDueDate: DateTime(2026, 12, 31),
        repeat: BillRepeat.monthly,
        anchorDay: 31,
      );
      expect(next, DateTime(2027, 1, 31));
    });

    test('Yearly Feb 29 returns to Feb 28 then back to Feb 29 in next leap year', () {
      final y2029 = DateMath.nextDueDate(
        currentDueDate: DateTime(2028, 2, 29),
        repeat: BillRepeat.yearly,
        anchorDay: 29,
      );
      expect(y2029, DateTime(2029, 2, 28));

      final y2032 = DateMath.nextDueDate(
        currentDueDate: DateTime(2031, 2, 28),
        repeat: BillRepeat.yearly,
        anchorDay: 29,
      );
      expect(y2032, DateTime(2032, 2, 29));
    });

    test('One-time bill returns null for next due date', () {
      final next = DateMath.nextDueDate(
        currentDueDate: DateTime(2026, 5, 10),
        repeat: BillRepeat.once,
        anchorDay: 10,
      );
      expect(next, isNull);
    });
  });

  group('DateMath — reminder & overdue helpers', () {
    test('Calculates 3 days before reminder at 9:00 AM', () {
      final remindAt = DateMath.reminderDateTime(
        dueDate: DateTime(2026, 1, 10),
        remindOption: BillRemindOption.threeDaysBefore,
        hour: 9,
        minute: 0,
      );
      expect(remindAt, DateTime(2026, 1, 7, 9, 0));
    });

    test('Overdue badge text is clear and singular/plural accurate', () {
      final now = DateTime(2026, 12, 29);
      expect(DateMath.dueBadgeLabel(DateTime(2026, 12, 28), now: now), '1 day overdue');
      expect(DateMath.dueBadgeLabel(DateTime(2026, 12, 26), now: now), '3 days overdue');
      expect(DateMath.dueBadgeLabel(DateTime(2026, 12, 29), now: now), 'Due today');
      expect(DateMath.dueBadgeLabel(DateTime(2026, 12, 30), now: now), 'Due tomorrow');
      expect(DateMath.dueBadgeLabel(DateTime(2027, 1, 2), now: now), 'In 4 days');
    });
  });
}
