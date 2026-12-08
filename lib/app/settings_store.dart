import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/prayer_hour.dart';
import '../models/settings_options.dart';

/// One hour of prayer placed on the calendar: which hour, and when it next
/// falls.
class HourOccurrence {
  const HourOccurrence(this.hour, this.at);

  final PrayerHour hour;
  final DateTime at;
}

/// The reader's settings, held for the whole app and written through to
/// the device on every change. Loaded once before the first frame (see
/// main.dart), so nothing ever renders with defaults and then jumps.
///
/// Every setter writes to [SharedPreferences] and notifies listeners. The
/// home screen, the settings screen, and the notification scheduler all
/// listen; nothing passes settings down by hand any more.
class SettingsStore extends ChangeNotifier {
  SettingsStore._(this._prefs);

  final SharedPreferences _prefs;

  static Future<SettingsStore> load() async {
    return SettingsStore._(await SharedPreferences.getInstance());
  }

  static const String _bellVoiceKey = 'bell_voice';
  static const String _vibrateKey = 'vibrate';
  static const String _textSizeKey = 'text_size';
  static const String _keepAwakeKey = 'keep_awake';
  static const String _askedForBellsKey = 'asked_for_bells';
  static String _bellKey(PrayerHour hour) => 'bell.${hour.id}';
  static String _timeKey(PrayerHour hour) => 'time.${hour.id}';

  // The hours.

  /// Whether [hour]'s bell rings.
  bool bellOn(PrayerHour hour) =>
      _prefs.getBool(_bellKey(hour)) ?? hour.bellOnByDefault;

  Future<void> setBellOn(PrayerHour hour, bool value) async {
    await _prefs.setBool(_bellKey(hour), value);
    notifyListeners();
  }

  /// When [hour] falls. Fixed hours always return their default, even if a
  /// stale value were somehow stored.
  TimeOfDay timeOf(PrayerHour hour) {
    if (!hour.adjustable) return hour.defaultTime;
    final int? minutes = _prefs.getInt(_timeKey(hour));
    if (minutes == null) return hour.defaultTime;
    return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
  }

  Future<void> setTimeOf(PrayerHour hour, TimeOfDay time) async {
    assert(hour.adjustable, '${hour.name} keeps a fixed time.');
    if (!hour.adjustable) return;
    await _prefs.setInt(_timeKey(hour), time.hour * 60 + time.minute);
    notifyListeners();
  }

  /// Every hour in the order it falls through the day, by the reader's own
  /// times.
  List<PrayerHour> get hoursInOrder {
    int minutes(PrayerHour h) => timeOf(h).hour * 60 + timeOf(h).minute;
    return List<PrayerHour>.of(PrayerHour.values)
      ..sort((PrayerHour a, PrayerHour b) => minutes(a).compareTo(minutes(b)));
  }

  /// Whether [hour] belongs on the home screen's "next hour". The Angelus
  /// hours always do, since a silenced bell does not cancel the prayer; the
  /// Morning Offering and the Examen do only once the reader turns them on.
  bool isKept(PrayerHour hour) => hour.isAngelus || bellOn(hour);

  /// The next kept hour strictly after [now].
  HourOccurrence nextHour(DateTime now) {
    HourOccurrence? best;
    for (final PrayerHour hour in PrayerHour.values) {
      if (!isKept(hour)) continue;
      final TimeOfDay t = timeOf(hour);
      DateTime at = DateTime(now.year, now.month, now.day, t.hour, t.minute);
      if (!at.isAfter(now)) {
        at = DateTime(now.year, now.month, now.day + 1, t.hour, t.minute);
      }
      if (best == null || at.isBefore(best.at)) {
        best = HourOccurrence(hour, at);
      }
    }
    // The Angelus hours are always kept, so there is always a next hour.
    return best!;
  }

  // Sound.

  BellVoice get bellVoice =>
      _byName(BellVoice.values, _prefs.getString(_bellVoiceKey)) ??
      BellVoice.solesmes;

  Future<void> setBellVoice(BellVoice value) async {
    await _prefs.setString(_bellVoiceKey, value.name);
    notifyListeners();
  }

  bool get vibrate => _prefs.getBool(_vibrateKey) ?? false;

  Future<void> setVibrate(bool value) async {
    await _prefs.setBool(_vibrateKey, value);
    notifyListeners();
  }

  // Prayer.

  PrayerTextSize get textSize =>
      _byName(PrayerTextSize.values, _prefs.getString(_textSizeKey)) ??
      PrayerTextSize.medium;

  Future<void> setTextSize(PrayerTextSize value) async {
    await _prefs.setString(_textSizeKey, value.name);
    notifyListeners();
  }

  bool get keepAwake => _prefs.getBool(_keepAwakeKey) ?? true;

  Future<void> setKeepAwake(bool value) async {
    await _prefs.setBool(_keepAwakeKey, value);
    notifyListeners();
  }

  // First run.

  /// Whether the app has already asked, once, to ring the bells.
  bool get askedForBells => _prefs.getBool(_askedForBellsKey) ?? false;

  Future<void> markAskedForBells() => _prefs.setBool(_askedForBellsKey, true);

  /// Enum lookup by stored name that tolerates a value removed in a later
  /// version, falling back to the default rather than throwing.
  static T? _byName<T extends Enum>(List<T> values, String? name) {
    if (name == null) return null;
    for (final T value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}

/// Makes the [SettingsStore] available below it, and rebuilds whatever reads
/// it through [of] whenever a setting changes.
class SettingsScope extends InheritedNotifier<SettingsStore> {
  const SettingsScope({
    super.key,
    required SettingsStore store,
    required super.child,
  }) : super(notifier: store);

  static SettingsStore of(BuildContext context) {
    final SettingsScope? scope =
        context.dependOnInheritedWidgetOfExactType<SettingsScope>();
    assert(scope != null, 'No SettingsScope above this context.');
    return scope!.notifier!;
  }
}
