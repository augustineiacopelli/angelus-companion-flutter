import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/prayer_hour.dart';
import '../models/settings_options.dart';
import 'settings_store.dart';

/// Rings the hours. Each hour whose bell is on gets one daily repeating
/// local notification, scheduled by the operating system itself so it
/// arrives whether or not the app is running. Nothing leaves the device.
///
/// The scheduler listens to the [SettingsStore] and reschedules everything
/// on any change. Rescheduling is cheap (at most five notifications) and
/// doing all of it every time removes a whole class of stale-alarm bugs.
///
/// Android notes, because these are the parts that need a real device:
///
///  * A notification channel's sound and vibration cannot be changed after
///    it is created, so there is one channel per bell voice and vibration
///    setting ("bell_solesmes", "bell_solesmes_vibrate", ...). The sounds
///    are copies of the bell recordings in android/app/src/main/res/raw.
///  * Exact timing needs the SCHEDULE_EXACT_ALARM permission, which Android
///    14 and later deny by default. Without it the bell is scheduled as
///    inexact and may arrive some minutes late. See [requestExactTiming].
class BellScheduler {
  BellScheduler({required this.settings, required this.onOpenHour});

  final SettingsStore settings;

  /// Called when the reader taps a bell, with the hour it rang for.
  final void Function(PrayerHour hour) onOpenHour;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Serializes reschedules so two quick toggles cannot interleave.
  Future<void> _queue = Future<void>.value();

  bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Sets up time zones and the plugin, schedules the bells, and, if a bell
  /// launched the app, opens that hour's prayer once the first frame is up.
  Future<void> start() async {
    if (!_supported) return;
    try {
      tzdata.initializeTimeZones();
      final TimezoneInfo zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));

      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          // Permission is asked for deliberately, not at plugin start.
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestSoundPermission: false,
            requestBadgePermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (NotificationResponse r) =>
            _open(r.payload),
      );

      final NotificationAppLaunchDetails? launch =
          await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        _open(launch!.notificationResponse?.payload);
      }

      settings.addListener(reschedule);
      await reschedule();
    } catch (error, stack) {
      // A failure here must never keep the prayers themselves from opening.
      FlutterError.reportError(FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'bell_scheduler',
        context: ErrorDescription('while starting the bells'),
      ));
    }
  }

  void _open(String? payload) {
    final PrayerHour? hour = payload == null ? null : PrayerHour.byId(payload);
    if (hour != null) onOpenHour(hour);
  }

  /// Asks to show notifications. Returns whether they are allowed.
  Future<bool> requestPermission() async {
    if (!_supported) return false;
    final AndroidFlutterLocalNotificationsPlugin? android =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final IOSFlutterLocalNotificationsPlugin? ios =
        _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  /// Sends the reader to the system page that allows exact alarms (Android
  /// 14+). Not called automatically: it leaves the app for a settings page,
  /// which should only happen when the reader has asked for it.
  Future<void> requestExactTiming() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestExactAlarmsPermission();
    await reschedule();
  }

  /// Cancels every pending bell and schedules the ones that are on.
  Future<void> reschedule() {
    if (!_supported) return Future<void>.value();
    return _queue = _queue.then((_) => _reschedule()).catchError(
          (Object error, StackTrace stack) => FlutterError.reportError(
            FlutterErrorDetails(exception: error, stack: stack),
          ),
        );
  }

  Future<void> _reschedule() async {
    await _plugin.cancelAllPendingNotifications();

    final AndroidScheduleMode mode = await _canBeExact()
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    final NotificationDetails details =
        _details(settings.bellVoice, settings.vibrate);

    for (final PrayerHour hour in PrayerHour.values) {
      if (!settings.bellOn(hour)) continue;
      await _plugin.zonedSchedule(
        id: hour.index + 1,
        title: hour.bellTitle,
        body: hour.bellBody,
        payload: hour.id,
        scheduledDate: _nextInstanceOf(settings.timeOf(hour)),
        notificationDetails: details,
        androidScheduleMode: mode,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  Future<bool> _canBeExact() async {
    final AndroidFlutterLocalNotificationsPlugin? android =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return true;
    return await android.canScheduleExactNotifications() ?? false;
  }

  static tz.TZDateTime _nextInstanceOf(TimeOfDay time) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime at = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, time.hour, time.minute);
    if (!at.isAfter(now)) {
      at = tz.TZDateTime(
          tz.local, now.year, now.month, now.day + 1, time.hour, time.minute);
    }
    return at;
  }

  static NotificationDetails _details(BellVoice voice, bool vibrate) {
    final bool silent = voice == BellVoice.silence;
    final String channel = 'bell_${voice.name}${vibrate ? '_vibrate' : ''}';
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channel,
        silent ? 'Bells (silent)' : 'Bells (${voice.label})',
        channelDescription: 'The bell at each hour of prayer.',
        playSound: !silent,
        // Triple rings a single stroke here. The 3-3-3-9 pattern is played
        // in the app; a notification sound is one file.
        sound: silent ? null : RawResourceAndroidNotificationSound(voice.name),
        enableVibration: vibrate,
        category: AndroidNotificationCategory.reminder,
      ),
      // The bell recordings are not yet in the iOS bundle (they must be
      // added to the Runner target in Xcode), so iOS uses its default sound.
      iOS: DarwinNotificationDetails(presentSound: !silent),
    );
  }
}

/// Makes the [BellScheduler] reachable from the settings screen, which asks
/// for notification permission when a bell is switched on. Optional: with
/// no scope above (as in widget tests) there are simply no bells.
class BellScope extends InheritedWidget {
  const BellScope({super.key, required this.scheduler, required super.child});

  final BellScheduler scheduler;

  static BellScheduler? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<BellScope>()?.scheduler;

  @override
  bool updateShouldNotify(BellScope oldWidget) =>
      scheduler != oldWidget.scheduler;
}
