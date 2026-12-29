import 'package:flutter/material.dart';

import '../data/sample_bills.dart';
import '../models/app_settings.dart';
import '../models/bill.dart';
import '../services/billing_service.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../utils/date_math.dart';

class BillStore extends ChangeNotifier {
  BillStore({
    StorageService? storage,
    NotificationService? notifications,
    BillingService? billing,
  })  : _storage = storage ?? StorageService(),
        _notifications = notifications ?? NotificationService(),
        _billing = billing ?? BillingService();

  final StorageService _storage;
  final NotificationService _notifications;
  final BillingService _billing;

  List<Bill> _bills = [];
  AppSettings _settings = const AppSettings();
  bool _loaded = false;
  bool _notificationsEnabled = true;
  String? _pendingOpenBillId;

  bool get isLoaded => _loaded;
  bool get notificationsEnabled => _notificationsEnabled;
  AppSettings get settings => _settings;
  BillingService get billing => _billing;
  String? get pendingOpenBillId => _pendingOpenBillId;

  List<Bill> get allBills => List.unmodifiable(_bills);

  List<Bill> get overdueBills {
    final list = _bills.where((b) => !b.isPaid && DateMath.isOverdue(b)).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return list;
  }

  List<Bill> get upcomingBills {
    final list = _bills
        .where((b) => !b.isPaid && !DateMath.isOverdue(b))
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return list;
  }

  List<Bill> get paidBills {
    final list = _bills.where((b) => b.isPaid).toList()
      ..sort((a, b) {
        final da = a.paidDate ?? a.dueDate;
        final db = b.paidDate ?? b.dueDate;
        return db.compareTo(da);
      });
    return list;
  }

  /// Sum of all unpaid bills due in the current calendar month (plus any
  /// overdue bills still unpaid so the founder always sees what is actually owed).
  double get totalDueThisMonth {
    double total = 0;
    for (final bill in _bills) {
      if (bill.isPaid) continue;
      if (DateMath.isDueInCurrentMonth(bill) || DateMath.isOverdue(bill)) {
        total += bill.amount;
      }
    }
    return total;
  }

  Bill? findById(String id) {
    for (final bill in _bills) {
      if (bill.id == id) return bill;
    }
    return null;
  }

  String? consumePendingOpenBillId() {
    final id = _pendingOpenBillId;
    _pendingOpenBillId = null;
    return id;
  }

  Future<void> initialize() async {
    _settings = await _storage.loadSettings();
    _bills = await _storage.loadBills();

    // Seed clean Indian sample bills once on first install so the app feels
    // genuinely alive right away (and every item can be edited/paid/deleted).
    if (!_settings.seededSampleData && _bills.isEmpty) {
      _bills = buildSampleBills();
      _settings = _settings.copyWith(seededSampleData: true);
      await _storage.saveBills(_bills);
      await _storage.saveSettings(_settings);
    }

    // Initialize local notifications & capture cold-start tap payload.
    final launchBillId = await _notifications.initialize(
      onTapBill: (billId) {
        _pendingOpenBillId = billId;
        notifyListeners();
      },
    );
    if (launchBillId != null) {
      _pendingOpenBillId = launchBillId;
    }

    _notificationsEnabled = await _notifications.areNotificationsEnabled();

    // Initialize RevenueCat only if configured; otherwise safe Preview Mode.
    final remoteLifetime = await _billing.initialize();
    if (remoteLifetime && !_settings.hasLifetimeAccess) {
      _settings = _settings.copyWith(hasLifetimeAccess: true);
      await _storage.saveSettings(_settings);
    }

    if (_notificationsEnabled) {
      await _notifications.rescheduleAll(
        bills: _bills,
        hour: _settings.defaultReminderHour,
        minute: _settings.defaultReminderMinute,
      );
    }

    _loaded = true;
    notifyListeners();
  }

  Future<void> refreshNotificationPermission() async {
    _notificationsEnabled = await _notifications.areNotificationsEnabled();
    notifyListeners();
  }

  Future<bool> requestNotificationPermission() async {
    final granted = await _notifications.requestPermission();
    _notificationsEnabled = granted;
    if (granted) {
      await _notifications.rescheduleAll(
        bills: _bills,
        hour: _settings.defaultReminderHour,
        minute: _settings.defaultReminderMinute,
      );
    }
    notifyListeners();
    return granted;
  }

  Future<void> openNotificationSettings() async {
    await _notifications.openAppSettingsPage();
  }

  Future<void> sendTestNotification() async {
    final sample = overdueBills.isNotEmpty
        ? overdueBills.first
        : (upcomingBills.isNotEmpty ? upcomingBills.first : null);
    await _notifications.sendTestNotification(sampleBill: sample);
  }

  Future<void> completeOnboarding({
    required List<String> categories,
    required TimeOfDay reminderTime,
  }) async {
    _settings = _settings.copyWith(
      onboardingDone: true,
      selectedCategories: categories,
      defaultReminderHour: reminderTime.hour,
      defaultReminderMinute: reminderTime.minute,
    );
    await _storage.saveSettings(_settings);
    if (_notificationsEnabled) {
      await _notifications.rescheduleAll(
        bills: _bills,
        hour: reminderTime.hour,
        minute: reminderTime.minute,
      );
    }
    notifyListeners();
  }

  Future<BillingActionResult> purchaseLifetime() async {
    final res = await _billing.purchaseLifetime();
    if (res.unlocked) {
      _settings = _settings.copyWith(hasLifetimeAccess: true);
      await _storage.saveSettings(_settings);
      notifyListeners();
    }
    return res;
  }

  Future<BillingActionResult> restorePurchases() async {
    final res = await _billing.restorePurchases();
    if (res.unlocked) {
      _settings = _settings.copyWith(hasLifetimeAccess: true);
      await _storage.saveSettings(_settings);
      notifyListeners();
    }
    return res;
  }

  Future<void> addBill(Bill bill) async {
    final normalized = bill.copyWith(
      dueDate: DateMath.dateOnly(bill.dueDate),
      anchorDay: bill.dueDate.day,
    );
    _bills = [..._bills, normalized];
    await _storage.saveBills(_bills);
    await _notifications.scheduleForBill(
      bill: normalized,
      hour: _settings.defaultReminderHour,
      minute: _settings.defaultReminderMinute,
    );
    notifyListeners();
  }

  Future<void> updateBill(Bill updated) async {
    final existing = findById(updated.id);
    final newDue = DateMath.dateOnly(updated.dueDate);
    final dateChanged = existing == null ||
        DateMath.dateOnly(existing.dueDate) != newDue;
    final normalized = updated.copyWith(
      dueDate: newDue,
      anchorDay: dateChanged ? newDue.day : existing.anchorDay,
    );
    _bills = [
      for (final b in _bills) b.id == normalized.id ? normalized : b,
    ];
    await _storage.saveBills(_bills);
    await _notifications.scheduleForBill(
      bill: normalized,
      hour: _settings.defaultReminderHour,
      minute: _settings.defaultReminderMinute,
    );
    notifyListeners();
  }

  Future<void> deleteBill(String billId) async {
    final existing = findById(billId);
    _bills = _bills.where((b) => b.id != billId).toList();
    await _storage.saveBills(_bills);
    if (existing != null) {
      await _notifications.cancelForBill(existing);
    }
    notifyListeners();
  }

  /// Marks [billId] as paid, cancels its reminder, moves it into History,
  /// and creates the next occurrence automatically if it repeats.
  /// Returns the newly spawned repeating bill (or `null` if one-time).
  Future<Bill?> markAsPaid(String billId, {DateTime? paidOn}) async {
    final existing = findById(billId);
    if (existing == null || existing.isPaid) return null;

    final paidDay = DateMath.dateOnly(paidOn ?? DateTime.now());
    final paidCopy = existing.copyWith(isPaid: true, paidDate: paidDay);

    await _notifications.cancelForBill(existing);

    final nextDue = DateMath.nextDueDate(
      currentDueDate: existing.dueDate,
      repeat: existing.repeat,
      anchorDay: existing.anchorDay,
    );

    Bill? spawnedBill;
    final nextList = [
      for (final b in _bills) b.id == existing.id ? paidCopy : b,
    ];

    if (nextDue != null) {
      final uniqueSuffix = DateTime.now().microsecondsSinceEpoch;
      spawnedBill = Bill(
        id: 'bill-$uniqueSuffix',
        name: existing.name,
        amount: existing.amount,
        dueDate: nextDue,
        anchorDay: existing.anchorDay,
        category: existing.category,
        repeat: existing.repeat,
        remindOption: existing.remindOption,
        note: existing.note,
      );
      nextList.add(spawnedBill);
    }

    _bills = nextList;
    await _storage.saveBills(_bills);

    if (spawnedBill != null) {
      await _notifications.scheduleForBill(
        bill: spawnedBill,
        hour: _settings.defaultReminderHour,
        minute: _settings.defaultReminderMinute,
      );
    }

    notifyListeners();
    return spawnedBill;
  }

  Future<void> setDarkMode(bool enabled) async {
    _settings = _settings.copyWith(darkMode: enabled);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setDefaultReminderTime(TimeOfDay time) async {
    _settings = _settings.copyWith(
      defaultReminderHour: time.hour,
      defaultReminderMinute: time.minute,
    );
    await _storage.saveSettings(_settings);
    await _notifications.rescheduleAll(
      bills: _bills,
      hour: time.hour,
      minute: time.minute,
    );
    notifyListeners();
  }

  Future<void> resetSampleOnboardingForPreview() async {
    _settings = _settings.copyWith(
      onboardingDone: false,
      hasLifetimeAccess: false,
    );
    await _storage.saveSettings(_settings);
    notifyListeners();
  }
}
