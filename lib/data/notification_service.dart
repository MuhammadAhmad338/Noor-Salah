import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'models.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> init() async {
    if (kIsWeb) return;
    try {
      tzdata.initializeTimeZones();
      try {
        final current = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(current));
      } catch (_) {
        tz.setLocalLocation(tz.UTC);
      }

      const android = AndroidInitializationSettings('@drawable/ic_notification');
      const ios = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      await _plugin.initialize(
        const InitializationSettings(android: android, iOS: ios),
      );

      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.requestNotificationsPermission();
      _ready = true;
    } catch (error) {
      debugPrint('Notification init skipped: $error');
      _ready = false;
    }
  }

  Future<void> syncSchedule({
    required bool enabled,
    required DailyPrayers today,
    required DailyPrayers tomorrow,
  }) async {
    if (!_ready) return;
    await _plugin.cancelAll();
    if (!enabled) return;

    var id = 1;
    for (final day in [today, tomorrow]) {
      for (final slot in day.salahSlots) {
        if (!slot.time.isAfter(DateTime.now())) continue;
        await _plugin.zonedSchedule(
          id++,
          'Time for ${slot.id.english}',
          'Noor Salah · ${slot.id.arabic}  ·  It is time to pray ${slot.id.english}.',
          tz.TZDateTime.from(slot.time, tz.local),
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'prayer_times',
              'Prayer times',
              channelDescription: 'Reminders for the five daily prayers',
              importance: Importance.max,
              priority: Priority.high,
              category: AndroidNotificationCategory.reminder,
            ),
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentSound: true,
              presentBadge: true,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        );
      }
    }
  }
}
