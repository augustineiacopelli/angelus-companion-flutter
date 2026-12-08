import 'package:flutter_test/flutter_test.dart';

import 'package:angelus_companion/models/devotions.dart';
import 'package:angelus_companion/models/liturgical_calendar.dart';

void main() {
  group('Easter', () {
    test('matches published dates', () {
      expect(LiturgicalCalendar.easter(2024), DateTime.utc(2024, 3, 31));
      expect(LiturgicalCalendar.easter(2025), DateTime.utc(2025, 4, 20));
      expect(LiturgicalCalendar.easter(2026), DateTime.utc(2026, 4, 5));
      expect(LiturgicalCalendar.easter(2027), DateTime.utc(2027, 3, 28));
      expect(LiturgicalCalendar.easter(2028), DateTime.utc(2028, 4, 16));
    });

    test('derives Ash Wednesday and Pentecost', () {
      expect(LiturgicalCalendar.ashWednesday(2027), DateTime.utc(2027, 2, 10));
      expect(LiturgicalCalendar.pentecost(2027), DateTime.utc(2027, 5, 16));
    });

    test('finds the First Sunday of Advent', () {
      expect(LiturgicalCalendar.firstSundayOfAdvent(2026),
          DateTime.utc(2026, 11, 29));
      expect(LiturgicalCalendar.firstSundayOfAdvent(2027),
          DateTime.utc(2027, 11, 28));
    });
  });

  group('Seasons', () {
    test('names the season of a day', () {
      expect(LiturgicalCalendar.seasonOf(DateTime(2026, 12, 8)),
          LiturgicalSeason.advent);
      expect(LiturgicalCalendar.seasonOf(DateTime(2026, 12, 25)),
          LiturgicalSeason.christmas);
      expect(LiturgicalCalendar.seasonOf(DateTime(2027, 1, 10)),
          LiturgicalSeason.christmas);
      expect(LiturgicalCalendar.seasonOf(DateTime(2027, 1, 11)),
          LiturgicalSeason.ordinary);
      expect(LiturgicalCalendar.seasonOf(DateTime(2027, 2, 10)),
          LiturgicalSeason.lent);
      expect(LiturgicalCalendar.seasonOf(DateTime(2027, 3, 21)),
          LiturgicalSeason.holyWeek);
      expect(LiturgicalCalendar.seasonOf(DateTime(2027, 3, 28)),
          LiturgicalSeason.easter);
      expect(LiturgicalCalendar.seasonOf(DateTime(2027, 5, 17)),
          LiturgicalSeason.ordinary);
    });
  });

  group('Regina Caeli', () {
    test('replaces the Angelus from Easter through Pentecost', () {
      expect(angelus.on(DateTime(2027, 3, 27, 18)).id, 'angelus');
      expect(angelus.on(DateTime(2027, 3, 28, 6)).id, 'regina_caeli');
      expect(angelus.on(DateTime(2027, 5, 16, 18)).id, 'regina_caeli');
      expect(angelus.on(DateTime(2027, 5, 17, 6)).id, 'angelus');
    });

    test('leaves devotions without a seasonal form alone', () {
      expect(examen.on(DateTime(2027, 4, 1)).id, 'examen');
    });
  });
}
