import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationSettings {
  final bool enabled;
  final TimeOfDay time;

  const NotificationSettings({
    this.enabled = true,
    this.time = const TimeOfDay(hour: 20, minute: 0),
  });

  NotificationSettings copyWith({
    bool? enabled,
    TimeOfDay? time,
  }) {
    return NotificationSettings(
      enabled: enabled ?? this.enabled,
      time: time ?? this.time,
    );
  }
}

class NotificationSettingsNotifier extends StateNotifier<NotificationSettings> {
  NotificationSettingsNotifier() : super(const NotificationSettings()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool('notifications_enabled') ?? true;
    final hour = prefs.getInt('notifications_hour') ?? 20;
    final minute = prefs.getInt('notifications_minute') ?? 0;

    state = NotificationSettings(
      enabled: enabled,
      time: TimeOfDay(hour: hour, minute: minute),
    );
  }

  Future<void> setEnabled(bool enabled) async {
    state = state.copyWith(enabled: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', enabled);
  }

  Future<void> setTime(TimeOfDay time) async {
    state = state.copyWith(time: time);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('notifications_hour', time.hour);
    await prefs.setInt('notifications_minute', time.minute);
  }
}

final notificationSettingsProvider =
    StateNotifierProvider<NotificationSettingsNotifier, NotificationSettings>(
        (ref) {
  return NotificationSettingsNotifier();
});
