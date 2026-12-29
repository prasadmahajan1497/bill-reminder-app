import 'package:flutter/material.dart';

class AppSettings {
  const AppSettings({
    this.defaultReminderHour = 9,
    this.defaultReminderMinute = 0,
    this.darkMode = false,
    this.onboardingDone = false,
    this.hasLifetimeAccess = false,
    this.selectedCategories = const [],
    this.seededSampleData = false,
  });

  final int defaultReminderHour;
  final int defaultReminderMinute;
  final bool darkMode;
  final bool onboardingDone;
  final bool hasLifetimeAccess;
  final List<String> selectedCategories;
  final bool seededSampleData;

  TimeOfDay get defaultReminderTime =>
      TimeOfDay(hour: defaultReminderHour, minute: defaultReminderMinute);

  AppSettings copyWith({
    int? defaultReminderHour,
    int? defaultReminderMinute,
    bool? darkMode,
    bool? onboardingDone,
    bool? hasLifetimeAccess,
    List<String>? selectedCategories,
    bool? seededSampleData,
  }) {
    return AppSettings(
      defaultReminderHour: defaultReminderHour ?? this.defaultReminderHour,
      defaultReminderMinute:
          defaultReminderMinute ?? this.defaultReminderMinute,
      darkMode: darkMode ?? this.darkMode,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      hasLifetimeAccess: hasLifetimeAccess ?? this.hasLifetimeAccess,
      selectedCategories: selectedCategories ?? this.selectedCategories,
      seededSampleData: seededSampleData ?? this.seededSampleData,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'defaultReminderHour': defaultReminderHour,
      'defaultReminderMinute': defaultReminderMinute,
      'darkMode': darkMode,
      'onboardingDone': onboardingDone,
      'hasLifetimeAccess': hasLifetimeAccess,
      'selectedCategories': selectedCategories,
      'seededSampleData': seededSampleData,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final cats = json['selectedCategories'];
    return AppSettings(
      defaultReminderHour: (json['defaultReminderHour'] as int?) ?? 9,
      defaultReminderMinute: (json['defaultReminderMinute'] as int?) ?? 0,
      darkMode: (json['darkMode'] as bool?) ?? false,
      onboardingDone: (json['onboardingDone'] as bool?) ?? false,
      hasLifetimeAccess: (json['hasLifetimeAccess'] as bool?) ?? false,
      selectedCategories: cats is List ? cats.cast<String>() : const [],
      seededSampleData: (json['seededSampleData'] as bool?) ?? false,
    );
  }
}
