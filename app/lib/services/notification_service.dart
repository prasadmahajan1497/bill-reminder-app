import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/bill.dart';
import '../utils/date_math.dart';
import '../utils/formatters.dart';

/// Reliable Android 13–15+ local notifications service with reboot persistence
/// and tap-to-open bill routing. Safely no-ops on Web preview.
class NotificationService {
  NotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  void Function(String billId)? _onTapBill;

  static const String _channelId = 'bill_reminders_channel';
  static const String _channelName = 'Bill Reminders';
  static const String _channelDesc =
      'Alerts before your saved bills are due so you never pay a late fee.';

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<String?> initialize({
    required void Function(String billId) onTapBill,
  }) async {
    _onTapBill = onTapBill;
    if (!_isAndroid) {
      _initialized = true;
      return null;
    }

    try {
      tz_data.initializeTimeZones();
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzInfo.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          _onTapBill?.call(payload);
        }
      },
    );

    _initialized = true;

    // Handle cold-start launches when the user tapped a notification while the
    // app was completely closed.
    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp == true) {
      final payload = launchDetails?.notificationResponse?.payload;
      if (payload != null && payload.isNotEmpty) {
        return payload;
      }
    }
    return null;
  }

  Future<bool> areNotificationsEnabled() async {
    if (!_isAndroid) return true;
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return (await android?.areNotificationsEnabled()) ?? false;
  }

  Future<bool> requestPermission() async {
    if (!_isAndroid) return true;
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission() ?? false;
    return granted;
  }

  Future<void> openAppSettingsPage() async {
    if (!_isAndroid) return;
    await openAppSettings();
  }

  Future<bool> canScheduleExactAlarms() async {
    if (!_isAndroid) return true;
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return (await android?.canScheduleExactNotifications()) ?? false;
  }

  Future<void> requestExactAlarmsIfNeeded() async {
    if (!_isAndroid) return;
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final canExact = await android?.canScheduleExactNotifications() ?? false;
    if (!canExact) {
      await android?.requestExactAlarmsPermission();
    }
  }

  NotificationDetails _details() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.max,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
      ),
    );
  }

  Future<void> scheduleForBill({
    required Bill bill,
    required int hour,
    required int minute,
  }) async {
    if (!_initialized || !_isAndroid) return;

    // Always clear any stale notification for this bill first.
    await cancelForBill(bill);
    if (bill.isPaid) return;

    final scheduledLocal = DateMath.reminderDateTime(
      dueDate: bill.dueDate,
      remindOption: bill.remindOption,
      hour: hour,
      minute: minute,
    );

    if (!scheduledLocal.isAfter(DateTime.now())) {
      // Do not schedule reminders in the past.
      return;
    }

    final enabled = await areNotificationsEnabled();
    if (!enabled) return;

    final canExact = await canScheduleExactAlarms();
    final mode = canExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    final tzTime = tz.TZDateTime.from(scheduledLocal, tz.local);
    final leadText = bill.remindOption == BillRemindOption.sameDay
        ? 'due today'
        : 'due on ${AppFormatters.shortDate(bill.dueDate)}';

    await _plugin.zonedSchedule(
      id: bill.notificationId,
      title: 'Bill Reminder: ${bill.name}',
      body: '${AppFormatters.rupee(bill.amount)} is $leadText. Tap to view.',
      scheduledDate: tzTime,
      notificationDetails: _details(),
      androidScheduleMode: mode,
      payload: bill.id,
    );
  }

  Future<void> cancelForBill(Bill bill) async {
    if (!_initialized || !_isAndroid) return;
    await _plugin.cancel(id: bill.notificationId);
  }

  Future<void> rescheduleAll({
    required List<Bill> bills,
    required int hour,
    required int minute,
  }) async {
    if (!_initialized || !_isAndroid) return;
    for (final bill in bills) {
      if (bill.isPaid) {
        await cancelForBill(bill);
      } else {
        await scheduleForBill(bill: bill, hour: hour, minute: minute);
      }
    }
  }

  /// Sends a friendly test alert referencing [sampleBill] so the user can
  /// verify both sound/popup delivery and tap-to-open Bill Details.
  Future<void> sendTestNotification({Bill? sampleBill}) async {
    if (!_initialized || !_isAndroid) return;
    final body = sampleBill != null
        ? 'Tap to open "${sampleBill.name}" (${AppFormatters.rupee(sampleBill.amount)}).'
        : 'Reminders are working! You will be alerted before bills are due.';

    await _plugin.show(
      id: 999901,
      title: 'Test Bill Reminder',
      body: body,
      notificationDetails: _details(),
      payload: sampleBill?.id,
    );
  }
}
