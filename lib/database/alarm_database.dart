import 'package:hive_flutter/hive_flutter.dart';

import '../models/alarm_model.dart';

class AlarmDatabase {
  AlarmDatabase._();

  static final AlarmDatabase instance = AlarmDatabase._();

  static const _alarmsBox = 'alarms_box';
  static const _settingsBox = 'settings_box';

  late Box _alarms;
  late Box _settings;

  Future<void> init() async {
    _alarms = await Hive.openBox(_alarmsBox);
    _settings = await Hive.openBox(_settingsBox);
  }

  List<AlarmModel> getAlarms() {
    return _alarms.values
        .map(
          (value) =>
              AlarmModel.fromMap(Map<dynamic, dynamic>.from(value as Map)),
        )
        .toList()
      ..sort((a, b) => a.nextTrigger().compareTo(b.nextTrigger()));
  }

  Future<void> saveAlarm(AlarmModel alarm) async {
    await _alarms.put(alarm.id, alarm.toMap());
  }

  Future<void> deleteAlarm(String id) async {
    await _alarms.delete(id);
  }

  bool getDarkMode() => _settings.get('darkMode', defaultValue: false) as bool;

  Future<void> setDarkMode(bool value) => _settings.put('darkMode', value);

  bool getGlobalVibration() =>
      _settings.get('globalVibration', defaultValue: true) as bool;

  Future<void> setGlobalVibration(bool value) =>
      _settings.put('globalVibration', value);

  int getDefaultSnooze() =>
      _settings.get('defaultSnooze', defaultValue: 5) as int;

  Future<void> setDefaultSnooze(int value) =>
      _settings.put('defaultSnooze', value);

  Future<void> recordWakeUp(DateTime time) async {
    final entries = List<String>.from(
      _settings.get('wakeUps', defaultValue: <String>[]),
    );
    entries.add(time.toIso8601String());
    await _settings.put('wakeUps', entries.take(90).toList());
  }

  List<DateTime> getWakeUps() {
    final entries = List<String>.from(
      _settings.get('wakeUps', defaultValue: <String>[]),
    );
    return entries.map(DateTime.parse).toList();
  }
}
