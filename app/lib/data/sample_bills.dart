import '../models/bill.dart';
import '../utils/date_math.dart';

/// Realistic Indian sample bills so the founder can immediately feel the app
/// on first launch (and still edit, pay, or delete any of them).
List<Bill> buildSampleBills({DateTime? now}) {
  final today = DateMath.dateOnly(now ?? DateTime.now());
  return [
    Bill(
      id: 'sample-electricity',
      name: 'Electricity Bill',
      amount: 2450,
      dueDate: today.subtract(const Duration(days: 2)),
      anchorDay: today.subtract(const Duration(days: 2)).day,
      category: 'Electricity',
      repeat: BillRepeat.monthly,
      remindOption: BillRemindOption.oneDayBefore,
      note: 'Consumer ID: MH-402198',
    ),
    Bill(
      id: 'sample-rent',
      name: 'House Rent',
      amount: 14000,
      dueDate: today.add(const Duration(days: 3)),
      anchorDay: 31, // Demonstrates the 31st-of-month rule!
      category: 'Rent',
      repeat: BillRepeat.monthly,
      remindOption: BillRemindOption.threeDaysBefore,
      note: 'Pay via UPI before 5 PM',
    ),
    Bill(
      id: 'sample-wifi',
      name: 'Jio Fiber Wi-Fi',
      amount: 825,
      dueDate: today.add(const Duration(days: 6)),
      anchorDay: today.add(const Duration(days: 6)).day,
      category: 'Wi-Fi',
      repeat: BillRepeat.monthly,
      remindOption: BillRemindOption.oneDayBefore,
      note: '30 Mbps home broadband plan',
    ),
    Bill(
      id: 'sample-credit-card',
      name: 'HDFC Credit Card',
      amount: 6840,
      dueDate: today.add(const Duration(days: 12)),
      anchorDay: today.add(const Duration(days: 12)).day,
      category: 'Credit Card',
      repeat: BillRepeat.monthly,
      remindOption: BillRemindOption.threeDaysBefore,
      note: 'Pay full amount due to avoid interest',
    ),
    Bill(
      id: 'sample-phone-paid',
      name: 'Airtel Mobile Recharge',
      amount: 349,
      dueDate: today.subtract(const Duration(days: 10)),
      anchorDay: today.subtract(const Duration(days: 10)).day,
      category: 'Phone',
      repeat: BillRepeat.monthly,
      remindOption: BillRemindOption.sameDay,
      note: '28-day prepaid pack',
      isPaid: true,
      paidDate: today.subtract(const Duration(days: 11)),
    ),
  ];
}
