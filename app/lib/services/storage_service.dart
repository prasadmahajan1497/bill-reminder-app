import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/bill.dart';

/// Local-only on-phone storage backed by SharedPreferences.
/// No login, no server, zero cloud uploads.
class StorageService {
  static const String _billsKey = 'bill_reminder_bills_v1';
  static const String _settingsKey = 'bill_reminder_settings_v1';

  Future<List<Bill>> loadBills() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_billsKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => Bill.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveBills(List<Bill> bills) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(bills.map((b) => b.toJson()).toList());
    await prefs.setString(_billsKey, encoded);
  }

  Future<AppSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_settingsKey);
    if (raw == null || raw.isEmpty) return const AppSettings();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return AppSettings.fromJson(decoded);
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }
}
