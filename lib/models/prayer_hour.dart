import 'package:flutter/material.dart' show TimeOfDay;

import 'devotion.dart';
import 'devotions.dart' as texts;

/// The hours of prayer the app keeps through the day, listed in the order
/// they fall by default. Code that needs them in time order should sort by
/// the reader's own times, since the Morning Offering can be moved.
///
/// The three Angelus hours are fixed by tradition. The Morning Offering and
/// the Examen belong to the reader's own waking and sleeping, so their times
/// can be moved and they start with their bells off.
enum PrayerHour {
  morningAngelus(
    id: 'angelus_morning',
    settingsLabel: 'Morning Angelus',
    devotion: texts.angelus,
    titlePrefix: 'The Morning',
    defaultTime: TimeOfDay(hour: 6, minute: 0),
    bellTitle: 'The morning bell',
    bellBody: 'Pause where you are, and pray.',
  ),
  morningOffering(
    id: 'morning_offering',
    settingsLabel: 'Morning Offering',
    devotion: texts.morningOffering,
    defaultTime: TimeOfDay(hour: 7, minute: 0),
    adjustable: true,
    bellOnByDefault: false,
    bellTitle: 'The morning',
    bellBody: 'Offer the day before it begins.',
  ),
  noonAngelus(
    id: 'angelus_noon',
    settingsLabel: 'Midday Angelus',
    devotion: texts.angelus,
    titlePrefix: 'The Noonday',
    defaultTime: TimeOfDay(hour: 12, minute: 0),
    bellTitle: 'The noon bell',
    bellBody: 'Pause where you are, and pray.',
  ),
  eveningAngelus(
    id: 'angelus_evening',
    settingsLabel: 'Evening Angelus',
    devotion: texts.angelus,
    titlePrefix: 'The Evening',
    defaultTime: TimeOfDay(hour: 18, minute: 0),
    bellTitle: 'The evening bell',
    bellBody: 'Pause where you are, and pray.',
  ),
  examen(
    id: 'examen',
    settingsLabel: 'Examen',
    devotion: texts.examen,
    defaultTime: TimeOfDay(hour: 21, minute: 0),
    adjustable: true,
    bellOnByDefault: false,
    bellTitle: 'The close of the day',
    bellBody: 'Look back over the day with God.',
  );

  const PrayerHour({
    required this.id,
    required this.settingsLabel,
    required this.devotion,
    required this.defaultTime,
    required this.bellTitle,
    required this.bellBody,
    this.titlePrefix,
    this.adjustable = false,
    this.bellOnByDefault = true,
  });

  /// Stable identifier, used as a preference key and notification payload.
  final String id;

  /// The row's name on the settings screen.
  final String settingsLabel;

  /// The devotion prayed at this hour, before any seasonal substitution.
  final Devotion devotion;

  /// "The Morning" in "The Morning Angelus". Null means plain "The".
  final String? titlePrefix;

  final TimeOfDay defaultTime;

  /// Whether the reader can move this hour. The Angelus hours cannot.
  final bool adjustable;

  final bool bellOnByDefault;

  /// The notification title. Deliberately season-neutral ("The noon bell"
  /// rather than "Time for the Angelus") because a repeating daily
  /// notification is scheduled once and cannot change its words at Easter.
  final String bellTitle;

  /// The notification's one line beneath the title, season-neutral for the
  /// same reason as [bellTitle].
  final String bellBody;

  /// Whether this hour belongs to the Angelus, the app's center. Angelus
  /// hours appear on the home screen whether or not their bell rings.
  bool get isAngelus => devotion.id == texts.angelus.id;

  /// The hour's full title for a given devotion, e.g. "The Noonday Angelus"
  /// or, in Eastertide, "The Noonday Regina Caeli".
  String titleFor(Devotion prayed) =>
      '${titlePrefix ?? 'The'} ${prayed.name}';

  static PrayerHour? byId(String id) {
    for (final PrayerHour hour in values) {
      if (hour.id == id) return hour;
    }
    return null;
  }
}
