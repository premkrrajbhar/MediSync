import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import '../../features/medication/models/medicine.dart';

class LocalNotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> initialize() async {
    try {
      timezone_data.initializeTimeZones();
      final localTimeZone = await FlutterTimezone.getLocalTimezone();
      timezone.setLocalLocation(timezone.getLocation(localTimeZone.identifier));
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings(
            '@drawable/medisync_noti_icon',
          ),
        ),
      );
      _ready = true;
    } on Object {
      // Keep the app available if a device or test environment has no notification plugin.
      _ready = false;
    }
  }

  Future<bool> requestPermissions() async {
    if (!_ready) return false;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return false;
    final notificationPermission = await android
        .requestNotificationsPermission();
    if (notificationPermission == false) return false;
    var exactAlarmsAllowed =
        await android.canScheduleExactNotifications() ?? true;
    if (!exactAlarmsAllowed) {
      exactAlarmsAllowed =
          await android.requestExactAlarmsPermission() ?? false;
    }
    return exactAlarmsAllowed;
  }

  Future<bool> canDeliverReminders() async {
    if (!_ready) return false;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return false;
    final notificationsAllowed =
        await android.areNotificationsEnabled() ?? true;
    final exactAlarmsAllowed =
        await android.canScheduleExactNotifications() ?? true;
    return notificationsAllowed && exactAlarmsAllowed;
  }

  Future<void> refreshSchedules(Iterable<Medicine> medicines) async {
    if (!_ready) return;
    await _plugin.cancelAll();
    if (!await canDeliverReminders()) return;
    final active = medicines
        .where(
          (medicine) =>
              medicine.isVerified && medicine.isActiveOn(DateTime.now()),
        )
        .toList();
    final today = DateTime.now();
    active.addAll(
      medicines.where(
        (medicine) => medicine.isVerified && medicine.startDate.isAfter(today),
      ),
    );
    if (active.isEmpty) return;

    // Keep the total number of one-shot alarms below Android's per-app alarm limit.
    final reminderSlotsPerDay = active.fold<int>(
      0,
      (total, medicine) => total + medicine.times.length,
    );
    final horizonDays = (400 ~/ reminderSlotsPerDay).clamp(1, 365);
    for (final medicine in active) {
      final firstDate = medicine.startDate.isAfter(today)
          ? DateTime(
              medicine.startDate.year,
              medicine.startDate.month,
              medicine.startDate.day,
            )
          : DateTime(today.year, today.month, today.day);
      final scheduledDays = medicine.durationDays == null
          ? horizonDays
          : medicine.durationDays!.clamp(1, horizonDays);
      for (var dayOffset = 0; dayOffset < scheduledDays; dayOffset++) {
        final date = DateTime(
          firstDate.year,
          firstDate.month,
          firstDate.day + dayOffset,
        );
        if (!medicine.isActiveOn(date)) continue;
        for (final time in medicine.times) {
          final parts = time.split(':');
          final hour = int.parse(parts[0]);
          final minute = int.parse(parts[1]);
          final scheduledDate = timezone.TZDateTime(
            timezone.local,
            date.year,
            date.month,
            date.day,
            hour,
            minute,
          );
          if (!scheduledDate.isAfter(timezone.TZDateTime.now(timezone.local))) {
            continue;
          }
          await _plugin.zonedSchedule(
            id: _notificationId(medicine.id, time, date),
            title: 'MediSync medication reminder',
            body: 'Open MediSync to check your scheduled dose.',
            scheduledDate: scheduledDate,
            notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(
                icon: "medisync_noti_icon",
                'medisync_doses',
                'Medication reminders',
                channelDescription:
                    'Reminders for medication times you entered in MediSync.',
                importance: Importance.high,
                priority: Priority.high,
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            payload: jsonEncode({'medicineId': medicine.id, 'time': time}),
          );
        }
      }
    }
  }

  Future<void> cancelAll() async {
    if (_ready) await _plugin.cancelAll();
  }

  int _notificationId(String medicineId, String time, DateTime date) {
    final input = '$medicineId|$time|${date.year}-${date.month}-${date.day}';
    var hash = 0x811c9dc5;
    for (final byte in utf8.encode(input)) {
      hash = ((hash ^ byte) * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }
}
