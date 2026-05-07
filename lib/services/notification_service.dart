import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/alarm_model.dart';
import '../screens/alarm_ring_screen.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();
  static final navigatorKey = GlobalKey<NavigatorState>();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: darwin),
      onDidReceiveNotificationResponse: (_) {
        navigatorKey.currentState?.pushNamed(AlarmRingScreen.routeName);
      },
    );

    if (Platform.isAndroid) {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestExactAlarmsPermission();
    }
  }

  Future<void> scheduleAlarm(AlarmModel alarm) async {
    await cancelAlarm(alarm.id);
    if (!alarm.isEnabled) return;

    if (alarm.repeatDays.isEmpty) {
      await _scheduleOne(alarm, alarm.nextTrigger(), alarm.id.hashCode);
      return;
    }

    for (final day in alarm.repeatDays) {
      final trigger = _nextWeekday(day, alarm.hour, alarm.minute);
      await _scheduleOne(alarm, trigger, '${alarm.id}-$day'.hashCode);
    }
  }

  Future<void> _scheduleOne(AlarmModel alarm, DateTime trigger, int id) async {
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'alarm_channel',
        'Alarms',
        channelDescription: 'Scheduled alarm alerts',
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        fullScreenIntent: true,
        playSound: true,
        enableVibration: alarm.vibration,
        ticker: alarm.name,
        visibility: NotificationVisibility.public,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.timeSensitive,
        sound: alarm.tone == 'Default' ? null : alarm.tone,
      ),
    );

    await _plugin.zonedSchedule(
      id,
      alarm.name,
      'Time to wake up',
      tz.TZDateTime.from(trigger, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: alarm.id,
      matchDateTimeComponents: alarm.repeatDays.isEmpty
          ? null
          : DateTimeComponents.dayOfWeekAndTime,
    );
  }

  DateTime _nextWeekday(int weekday, int hour, int minute) {
    final now = DateTime.now();
    var candidate = DateTime(now.year, now.month, now.day, hour, minute);
    while (candidate.weekday != weekday || !candidate.isAfter(now)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }

  Future<void> cancelAlarm(String id) async {
    await _plugin.cancel(id.hashCode);
    for (var day = 1; day <= 7; day++) {
      await _plugin.cancel('$id-$day'.hashCode);
    }
  }

  Future<void> showSnooze(AlarmModel alarm) async {
    final next = DateTime.now().add(Duration(minutes: alarm.snoozeMinutes));
    await _scheduleOne(alarm, next, '${alarm.id}-snooze'.hashCode);
  }
}
