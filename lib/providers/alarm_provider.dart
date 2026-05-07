import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../database/alarm_database.dart';
import '../models/alarm_model.dart';
import '../services/home_widget_service.dart';
import '../services/notification_service.dart';

class AlarmProvider extends ChangeNotifier {
  final _db = AlarmDatabase.instance;
  final _uuid = const Uuid();

  List<AlarmModel> _alarms = [];
  bool _isDarkMode = false;
  bool _globalVibration = true;
  int _defaultSnooze = 5;

  List<AlarmModel> get alarms => _alarms;
  bool get isDarkMode => _isDarkMode;
  bool get globalVibration => _globalVibration;
  int get defaultSnooze => _defaultSnooze;

  AlarmModel? get nextAlarm {
    final enabled = _alarms.where((alarm) => alarm.isEnabled).toList();
    if (enabled.isEmpty) return null;
    enabled.sort((a, b) => a.nextTrigger().compareTo(b.nextTrigger()));
    return enabled.first;
  }

  List<DateTime> get wakeUps => _db.getWakeUps();

  Future<void> load() async {
    _alarms = _db.getAlarms();
    _isDarkMode = _db.getDarkMode();
    _globalVibration = _db.getGlobalVibration();
    _defaultSnooze = _db.getDefaultSnooze();
    await HomeWidgetService.updateNextAlarm(nextAlarm);
    notifyListeners();
  }

  Future<void> addAlarm({
    required String name,
    required TimeOfDay time,
    required List<int> repeatDays,
    required String tone,
    required double volume,
    required bool vibration,
    required bool snooze,
    required int snoozeMinutes,
  }) async {
    final alarm = AlarmModel(
      id: _uuid.v4(),
      name: name.trim().isEmpty ? 'Alarm' : name.trim(),
      hour: time.hour,
      minute: time.minute,
      repeatDays: repeatDays,
      tone: tone,
      volume: volume,
      vibration: vibration,
      snooze: snooze,
      snoozeMinutes: snoozeMinutes,
      createdAt: DateTime.now(),
    );
    await _saveAndSchedule(alarm);
  }

  Future<void> updateAlarm(AlarmModel alarm) => _saveAndSchedule(alarm);

  Future<void> toggleAlarm(AlarmModel alarm, bool value) async {
    await _saveAndSchedule(alarm.copyWith(isEnabled: value));
  }

  Future<void> deleteAlarm(AlarmModel alarm) async {
    await NotificationService.instance.cancelAlarm(alarm.id);
    await _db.deleteAlarm(alarm.id);
    await load();
  }

  Future<void> snoozeAlarm(AlarmModel alarm) async {
    if (alarm.snooze) {
      await NotificationService.instance.showSnooze(alarm);
    }
  }

  Future<void> recordWakeUp() async {
    await _db.recordWakeUp(DateTime.now());
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    await _db.setDarkMode(value);
    notifyListeners();
  }

  Future<void> setGlobalVibration(bool value) async {
    _globalVibration = value;
    await _db.setGlobalVibration(value);
    notifyListeners();
  }

  Future<void> setDefaultSnooze(int value) async {
    _defaultSnooze = value;
    await _db.setDefaultSnooze(value);
    notifyListeners();
  }

  Future<void> _saveAndSchedule(AlarmModel alarm) async {
    await _db.saveAlarm(alarm);
    await NotificationService.instance.scheduleAlarm(alarm);
    await load();
  }
}
