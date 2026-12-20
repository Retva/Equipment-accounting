import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore extends ChangeNotifier {
  static const _notifKey = 'settings_notifications';
  static const _remindKey = 'settings_reminders';
  static const _daysKey = 'settings_remind_days';

  bool notificationsEnabled = true;
  bool remindersEnabled = true;
  int remindDaysBefore = 3;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    notificationsEnabled = prefs.getBool(_notifKey) ?? true;
    remindersEnabled = prefs.getBool(_remindKey) ?? true;
    remindDaysBefore = prefs.getInt(_daysKey) ?? 3;
    notifyListeners();
  }

  Future<void> setNotifications(bool value) async {
    notificationsEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notifKey, value);
    notifyListeners();
  }

  Future<void> setReminders(bool value) async {
    remindersEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_remindKey, value);
    notifyListeners();
  }

  Future<void> setRemindDays(int days) async {
    remindDaysBefore = days;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_daysKey, days);
    notifyListeners();
  }
}
