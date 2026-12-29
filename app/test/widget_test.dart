import 'package:bill_reminder/controllers/bill_store.dart';
import 'package:bill_reminder/main.dart';
import 'package:bill_reminder/models/bill.dart';
import 'package:bill_reminder/services/notification_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeNotifications extends NotificationService {
  @override
  Future<String?> initialize({
    required void Function(String billId) onTapBill,
  }) async =>
      null;

  @override
  Future<bool> areNotificationsEnabled() async => true;

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> scheduleForBill({
    required Bill bill,
    required int hour,
    required int minute,
  }) async {}

  @override
  Future<void> cancelForBill(Bill bill) async {}

  @override
  Future<void> rescheduleAll({
    required List<Bill> bills,
    required int hour,
    required int minute,
  }) async {}

  @override
  Future<void> sendTestNotification({Bill? sampleBill}) async {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Full flow: Onboarding -> Lifetime Paywall -> Home -> History',
      (WidgetTester tester) async {
    final store = BillStore(notifications: _FakeNotifications());
    await store.initialize();

    await tester.pumpWidget(BillReminderApp(store: store));
    await tester.pumpAndSettle();

    // Onboarding step 1
    expect(find.textContaining('Never pay a'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    // Onboarding step 2
    expect(find.textContaining('Which bills do you'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Onboarding step 3
    expect(find.textContaining('When should we'), findsOneWidget);
    await tester.tap(find.text('See My Plan'));
    await tester.pumpAndSettle();

    // Hard Lifetime Paywall (Preview Mode)
    expect(find.textContaining('Your bill setup'), findsOneWidget);
    expect(find.text('Unlock Lifetime (Preview — Free)'), findsOneWidget);
    await tester.tap(find.text('Unlock Lifetime (Preview — Free)'));
    await tester.pumpAndSettle();

    // Let the unlock confirmation SnackBar auto-dismiss so it doesn't cover the FAB
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Home screen with sample Indian bills
    expect(find.text('Bill Reminder'), findsOneWidget);
    expect(find.text('Overdue Bills'), findsOneWidget);
    expect(find.text('Electricity Bill'), findsOneWidget);
    expect(find.text('House Rent'), findsOneWidget);

    // Check Add Bill validation rejects empty name & zero amount
    await tester.tap(find.text('Add Bill'));
    await tester.pumpAndSettle();
    final saveBill = find.text('Save Bill');
    await tester.scrollUntilVisible(
      saveBill,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(saveBill);
    await tester.tap(saveBill);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a bill name.'), findsOneWidget);
    expect(find.text('Please enter the bill amount.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Tap House Rent (anchored to 31st) -> Mark as Paid -> creates next month
    final houseRent = find.text('House Rent');
    await tester.ensureVisible(houseRent);
    await tester.tap(houseRent);
    await tester.pumpAndSettle();
    expect(find.text('Bill Details'), findsOneWidget);

    final markPaid = find.text('Mark as Paid');
    await tester.scrollUntilVisible(
      markPaid,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(markPaid);
    await tester.tap(markPaid);
    await tester.pumpAndSettle();

    // Let confirmation SnackBar dismiss before switching tabs
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Verify paid bill moved to History
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('Paid History'), findsOneWidget);
    expect(find.text('House Rent'), findsOneWidget);
  });

  test('Repeating bill update keeps 31st anchor day when date unchanged',
      () async {
    final store = BillStore(notifications: _FakeNotifications());
    await store.initialize();

    final janBill = Bill(
      id: 'anchor-test',
      name: 'Studio Rent',
      amount: 10000,
      dueDate: DateTime(2026, 1, 31),
      anchorDay: 31,
      category: 'Rent',
      repeat: BillRepeat.monthly,
      remindOption: BillRemindOption.oneDayBefore,
    );
    await store.addBill(janBill);
    final febBill = await store.markAsPaid('anchor-test', paidOn: DateTime(2026, 1, 31));
    expect(febBill, isNotNull);
    expect(febBill!.dueDate, DateTime(2026, 2, 28));
    expect(febBill.anchorDay, 31);

    // Edit note only (date unchanged) -> anchorDay MUST stay 31
    await store.updateBill(febBill.copyWith(note: 'Updated UPI ID'));
    final marBill = await store.markAsPaid(febBill.id, paidOn: DateTime(2026, 2, 28));
    expect(marBill!.dueDate, DateTime(2026, 3, 31));
  });
}
