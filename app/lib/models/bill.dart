import 'package:flutter/material.dart';

enum BillRepeat {
  once('Once'),
  monthly('Monthly'),
  yearly('Yearly');

  const BillRepeat(this.label);
  final String label;

  static BillRepeat fromName(String? value) {
    return BillRepeat.values.firstWhere(
      (e) => e.name == value,
      orElse: () => BillRepeat.once,
    );
  }
}

enum BillRemindOption {
  sameDay(0, 'Same day'),
  oneDayBefore(1, '1 day before'),
  threeDaysBefore(3, '3 days before');

  const BillRemindOption(this.daysBefore, this.label);
  final int daysBefore;
  final String label;

  static BillRemindOption fromDays(int? days) {
    return BillRemindOption.values.firstWhere(
      (e) => e.daysBefore == days,
      orElse: () => BillRemindOption.oneDayBefore,
    );
  }
}

class BillCategory {
  const BillCategory(this.name, this.icon);
  final String name;
  final IconData icon;

  static const List<BillCategory> defaults = [
    BillCategory('Rent', Icons.home_rounded),
    BillCategory('Electricity', Icons.bolt_rounded),
    BillCategory('Wi-Fi', Icons.wifi_rounded),
    BillCategory('Credit Card', Icons.credit_card_rounded),
    BillCategory('Phone', Icons.smartphone_rounded),
    BillCategory('EMI', Icons.account_balance_rounded),
    BillCategory('Insurance', Icons.shield_rounded),
    BillCategory('Water / Gas', Icons.water_drop_rounded),
    BillCategory('Other', Icons.receipt_long_rounded),
  ];

  static IconData iconFor(String name) {
    return defaults
        .firstWhere(
          (c) => c.name.toLowerCase() == name.toLowerCase(),
          orElse: () => defaults.last,
        )
        .icon;
  }
}

class Bill {
  const Bill({
    required this.id,
    required this.name,
    required this.amount,
    required this.dueDate,
    required this.anchorDay,
    required this.category,
    required this.repeat,
    required this.remindOption,
    this.note = '',
    this.isPaid = false,
    this.paidDate,
  });

  final String id;
  final String name;
  final double amount;

  /// Date-only (year, month, day) representing when this bill is due.
  final DateTime dueDate;

  /// Original preferred day-of-month (1–31) so repeating bills set to the 31st
  /// return to the 31st after shorter months like Feb (28/29) and Apr (30).
  final int anchorDay;

  final String category;
  final BillRepeat repeat;
  final BillRemindOption remindOption;
  final String note;
  final bool isPaid;
  final DateTime? paidDate;

  /// Stable positive 31-bit integer ID for Android notifications.
  int get notificationId {
    var hash = 0x811c9dc5;
    for (final unit in id.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }

  Bill copyWith({
    String? id,
    String? name,
    double? amount,
    DateTime? dueDate,
    int? anchorDay,
    String? category,
    BillRepeat? repeat,
    BillRemindOption? remindOption,
    String? note,
    bool? isPaid,
    DateTime? paidDate,
    bool clearPaidDate = false,
  }) {
    return Bill(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      anchorDay: anchorDay ?? this.anchorDay,
      category: category ?? this.category,
      repeat: repeat ?? this.repeat,
      remindOption: remindOption ?? this.remindOption,
      note: note ?? this.note,
      isPaid: isPaid ?? this.isPaid,
      paidDate: clearPaidDate ? null : (paidDate ?? this.paidDate),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'dueDate': DateTime(dueDate.year, dueDate.month, dueDate.day).toIso8601String(),
      'anchorDay': anchorDay,
      'category': category,
      'repeat': repeat.name,
      'remindDaysBefore': remindOption.daysBefore,
      'note': note,
      'isPaid': isPaid,
      'paidDate': paidDate == null
          ? null
          : DateTime(paidDate!.year, paidDate!.month, paidDate!.day).toIso8601String(),
    };
  }

  factory Bill.fromJson(Map<String, dynamic> json) {
    final rawDue = DateTime.parse(json['dueDate'] as String);
    final due = DateTime(rawDue.year, rawDue.month, rawDue.day);
    final rawPaid = json['paidDate'] as String?;
    return Bill(
      id: json['id'] as String,
      name: json['name'] as String,
      amount: (json['amount'] as num).toDouble(),
      dueDate: due,
      anchorDay: (json['anchorDay'] as int?) ?? due.day,
      category: (json['category'] as String?) ?? 'Other',
      repeat: BillRepeat.fromName(json['repeat'] as String?),
      remindOption: BillRemindOption.fromDays(json['remindDaysBefore'] as int?),
      note: (json['note'] as String?) ?? '',
      isPaid: (json['isPaid'] as bool?) ?? false,
      paidDate: rawPaid == null
          ? null
          : () {
              final d = DateTime.parse(rawPaid);
              return DateTime(d.year, d.month, d.day);
            }(),
    );
  }
}
