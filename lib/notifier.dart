import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'state.dart';

/// Schedules the wake-up alarm and the water / eye / bedtime reminders.
class Notifier {
  Notifier._();

  static final FlutterLocalNotificationsPlugin _p = FlutterLocalNotificationsPlugin();

  static const int wakeId = 1;
  static const int bedId = 2;
  static const int snoozeId = 3;
  static const int waterBase = 100;
  static const int eyeBase = 200;

  static Future<void> init(void Function(String? payload) onTap) async {
    tzdata.initializeTimeZones();
    await _p.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (r) => onTap(r.payload),
    );
  }

  /// If the app was opened by tapping (or by the full-screen alarm of) a notification.
  static Future<String?> launchPayload() async {
    final d = await _p.getNotificationAppLaunchDetails();
    if (d != null && d.didNotificationLaunchApp) {
      return d.notificationResponse?.payload;
    }
    return null;
  }

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      _p.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  static Future<void> requestBasicPermissions() async {
    try {
      await _android?.requestNotificationsPermission();
    } catch (_) {}
  }

  /// Lets the alarm light up the screen over the lock screen and ring on time.
  static Future<void> requestAlarmPermissions() async {
    try {
      await _android?.requestExactAlarmsPermission();
    } catch (_) {}
    try {
      await _android?.requestFullScreenIntentPermission();
    } catch (_) {}
  }

  // ---- helpers ----
  static tz.TZDateTime _next(int minuteOfDay) {
    final n = DateTime.now();
    var t = DateTime(n.year, n.month, n.day, minuteOfDay ~/ 60, minuteOfDay % 60);
    if (!t.isAfter(n)) {
      t = DateTime(n.year, n.month, n.day + 1, minuteOfDay ~/ 60, minuteOfDay % 60);
    }
    // The instant is converted exactly; it repeats daily at the same moment.
    return tz.TZDateTime.from(t, tz.UTC);
  }

  static NotificationDetails _soft(String id, String name, String desc) => NotificationDetails(
        android: AndroidNotificationDetails(
          id,
          name,
          channelDescription: desc,
          importance: Importance.high,
          priority: Priority.high,
        ),
      );

  static NotificationDetails _alarmDetails() => NotificationDetails(
        android: AndroidNotificationDetails(
          'wake_alarm_v1',
          'Wake-up alarm',
          channelDescription: 'Rings at your wake-up time and opens the voice alarm',
          importance: Importance.max,
          priority: Priority.max,
          fullScreenIntent: true,
          category: AndroidNotificationCategory.alarm,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          additionalFlags: Int32List.fromList(<int>[4]), // keep ringing until opened
          visibility: NotificationVisibility.public,
          playSound: true,
          enableVibration: true,
          ongoing: true,
          autoCancel: false,
        ),
      );

  static Future<void> _sched({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime at,
    required NotificationDetails details,
    String? payload,
    bool daily = true,
    AndroidScheduleMode mode = AndroidScheduleMode.exactAllowWhileIdle,
  }) async {
    Future<void> go(AndroidScheduleMode m) => _p.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: at,
          notificationDetails: details,
          androidScheduleMode: m,
          payload: payload,
          matchDateTimeComponents: daily ? DateTimeComponents.time : null,
        );
    try {
      await go(mode);
    } catch (_) {
      try {
        // exact alarms not allowed: fall back to a slightly less precise one
        await go(AndroidScheduleMode.inexactAllowWhileIdle);
      } catch (_) {}
    }
  }

  // ---- public scheduling ----
  static Future<void> scheduleWake(AppState s) async {
    if (!s.alarmOn) return;
    await _sched(
      id: wakeId,
      title: 'Good morning, ${s.name} ☀️',
      body: 'Time to wake up! Tap to start your day.',
      at: _next(s.alarmMin),
      details: _alarmDetails(),
      payload: 'wake',
      mode: AndroidScheduleMode.alarmClock,
    );
  }

  /// Removes the ringing alarm notification, then puts tomorrow's alarm back.
  static Future<void> dismissWake(AppState s) async {
    try {
      await _p.cancel(id: wakeId);
    } catch (_) {}
    await scheduleWake(s);
  }

  static Future<void> snooze(AppState s, {int minutes = 5}) async {
    final at = tz.TZDateTime.now(tz.UTC).add(Duration(minutes: minutes));
    await _sched(
      id: snoozeId,
      title: 'Snooze over, ${s.name} ⏰',
      body: 'Time to wake up for real! Tap to continue.',
      at: at,
      details: _alarmDetails(),
      payload: 'wake',
      daily: false,
      mode: AndroidScheduleMode.alarmClock,
    );
  }

  static Future<void> cancelSnooze() async {
    try {
      await _p.cancel(id: snoozeId);
    } catch (_) {}
  }

  /// Shows a reminder right now so you can see how it looks. [kind] is water, eye or bed.
  static Future<void> testNow(AppState s, String kind) async {
    String title;
    String body;
    NotificationDetails details;
    if (kind == 'water') {
      title = 'Hey ${s.name} 💧 water time!';
      body = 'Drink a glass of water. Your body will thank you.';
      details = _soft('water_v1', 'Water reminders', 'Reminds you to drink water');
    } else if (kind == 'eye') {
      title = 'Hey ${s.name}, working since long? 👀';
      body = 'Rest your eyes now. Tap for a 2-3 minute eye break.';
      details = _soft('eye_v1', 'Eye break reminders', 'Reminds you to rest your eyes');
    } else {
      title = 'Hey ${s.name}, wind-down time 🌙';
      body = 'Put the screens away soon. Good sleep makes tomorrow better.';
      details = _soft('bed_v1', 'Bedtime reminder', 'Reminds you to wind down before bed');
    }
    try {
      await _p.show(id: 900, title: title, body: body, notificationDetails: details, payload: kind);
    } catch (_) {}
  }

  /// Rings the real alarm (full screen, voice) after a few seconds. Lock your phone first.
  static Future<void> testAlarmIn(AppState s, {int seconds = 10}) async {
    await _sched(
      id: snoozeId,
      title: 'Good morning, ${s.name} ☀️',
      body: 'Test alarm. Tap to start.',
      at: tz.TZDateTime.now(tz.UTC).add(Duration(seconds: seconds)),
      details: _alarmDetails(),
      payload: 'wake',
      daily: false,
      mode: AndroidScheduleMode.alarmClock,
    );
  }

  /// Rebuilds every reminder from the current settings.
  static Future<void> rescheduleAll(AppState s) async {
    try {
      await _p.cancelAll();
    } catch (_) {}

    await scheduleWake(s);

    if (s.waterOn) {
      var i = 0;
      for (var m = s.waterStart; m <= s.waterEnd && i < 20; m += s.waterEvery, i++) {
        await _sched(
          id: waterBase + i,
          title: 'Hey ${s.name} 💧 water time!',
          body: 'Drink a glass of water. Your body will thank you.',
          at: _next(m),
          details: _soft('water_v1', 'Water reminders', 'Reminds you to drink water'),
          payload: 'water',
        );
      }
    }

    if (s.eyeOn) {
      var i = 0;
      for (var m = s.eyeStart; m <= s.eyeEnd && i < 20; m += s.eyeEvery, i++) {
        await _sched(
          id: eyeBase + i,
          title: 'Hey ${s.name}, working since long? 👀',
          body: 'Rest your eyes now. Tap for a 2-3 minute eye break.',
          at: _next(m),
          details: _soft('eye_v1', 'Eye break reminders', 'Reminds you to rest your eyes'),
          payload: 'eye',
        );
      }
    }

    if (s.bedOn) {
      await _sched(
        id: bedId,
        title: 'Hey ${s.name}, wind-down time 🌙',
        body: 'Put the screens away soon. Good sleep makes tomorrow better.',
        at: _next((s.bedMin - s.bedLead) % 1440),
        details: _soft('bed_v1', 'Bedtime reminder', 'Reminds you to wind down before bed'),
        payload: 'bed',
      );
    }
  }
}
