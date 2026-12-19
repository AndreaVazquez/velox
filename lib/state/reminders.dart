import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_localizations.dart';

/// How many days ahead reminders are scheduled. Each launch and each finished
/// session schedules them again, so they stop after two weeks without use.
const kReminderDays = 14;

/// The local times at which to remind the user: one a day at [minutes] past
/// midnight, starting today unless the user has already practiced today or
/// the time has passed.
List<DateTime> planReminders({
  required DateTime now,
  required int minutes,
  required bool practicedToday,
  int days = kReminderDays,
}) {
  final times = <DateTime>[];
  for (var i = 0; i < days; i++) {
    final at = DateTime(now.year, now.month, now.day + i, minutes ~/ 60, minutes % 60);
    if (i == 0 && (practicedToday || !at.isAfter(now))) continue;
    times.add(at);
  }
  return times;
}

/// Picks one of the three reminder texts, changing from one day to the next.
(String, String) reminderText(AppLocalizations l, DateTime day) {
  final n = DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
  return switch (n % 3) {
    0 => (l.reminderTitle1, l.reminderBody1),
    1 => (l.reminderTitle2, l.reminderBody2),
    _ => (l.reminderTitle3, l.reminderBody3),
  };
}

/// Schedules the daily practice reminders.
abstract class Reminders {
  /// Asks the system for permission to show notifications.
  Future<bool> requestPermission();

  /// Replaces every pending reminder with one at each of [times].
  Future<void> replace(List<DateTime> times, AppLocalizations strings);

  Future<void> cancelAll();
}

/// [Reminders] backed by local notifications on Android, iOS and macOS.
class LocalNotificationReminders implements Reminders {
  LocalNotificationReminders._(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  static const _channelId = 'practice_reminders';
  static const _firstId = 1000;

  /// Whether the current platform can schedule local notifications.
  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  /// Returns null where notifications are not available or set-up fails.
  static Future<LocalNotificationReminders?> create() async {
    if (!supported) return null;
    try {
      tzdata.initializeTimeZones();
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
      final plugin = FlutterLocalNotificationsPlugin();
      const darwin = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
          iOS: darwin,
          macOS: darwin,
        ),
      );
      return LocalNotificationReminders._(plugin);
    } catch (e) {
      debugPrint('QuickCalc: reminders unavailable ($e)');
      return null;
    }
  }

  @override
  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, sound: true) ?? false;
    }
    final macos = _plugin.resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>();
    if (macos != null) {
      return await macos.requestPermissions(alert: true, sound: true) ?? false;
    }
    return false;
  }

  @override
  Future<void> replace(List<DateTime> times, AppLocalizations strings) async {
    await cancelAll();
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        strings.reminderChannel,
        channelDescription: strings.reminderChannelInfo,
        icon: 'ic_notification',
        color: const Color(0xFF3D4ED8),
        category: AndroidNotificationCategory.reminder,
      ),
      iOS: const DarwinNotificationDetails(),
      macOS: const DarwinNotificationDetails(),
    );
    for (var i = 0; i < times.length; i++) {
      final (title, body) = reminderText(strings, times[i]);
      await _plugin.zonedSchedule(
        id: _firstId + i,
        scheduledDate: _local(times[i]),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: title,
        body: body,
      );
    }
  }

  @override
  Future<void> cancelAll() => _plugin.cancelAll();

  /// The same wall-clock time in the device's time zone.
  static tz.TZDateTime _local(DateTime t) =>
      tz.TZDateTime(tz.local, t.year, t.month, t.day, t.hour, t.minute);
}
