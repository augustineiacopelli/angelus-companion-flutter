import 'dart:ui' show Color;

/// The seasons of the Church year as the home screen names them, each with
/// a softened version of its vestment color for the small mark beside it.
enum LiturgicalSeason {
  advent('Advent', Color(0xFF8A76A8)),
  christmas('Christmastide', Color(0xFFF4EFE6)),
  ordinary('Ordinary Time', Color(0xFF7F9A72)),
  lent('Lent', Color(0xFF8A76A8)),
  holyWeek('Holy Week', Color(0xFF8A76A8)),
  easter('Eastertide', Color(0xFFF4EFE6));

  const LiturgicalSeason(this.label, this.color);

  final String label;
  final Color color;
}

/// Date arithmetic for the Roman calendar, enough to name the season and to
/// know when the Regina Caeli replaces the Angelus. Everything is computed
/// on calendar dates in UTC so that daylight saving can never move a day.
class LiturgicalCalendar {
  const LiturgicalCalendar._();

  /// Easter Sunday for [year], by the anonymous Gregorian algorithm
  /// (Meeus/Jones/Butcher).
  static DateTime easter(int year) {
    final int a = year % 19;
    final int b = year ~/ 100;
    final int c = year % 100;
    final int d = b ~/ 4;
    final int e = b % 4;
    final int f = (b + 8) ~/ 25;
    final int g = (b - f + 1) ~/ 3;
    final int h = (19 * a + b - d - g + 15) % 30;
    final int i = c ~/ 4;
    final int k = c % 4;
    final int l = (32 + 2 * e + 2 * i - h - k) % 7;
    final int m = (a + 11 * h + 22 * l) ~/ 451;
    final int month = (h + l - 7 * m + 114) ~/ 31;
    final int day = ((h + l - 7 * m + 114) % 31) + 1;
    return DateTime.utc(year, month, day);
  }

  static DateTime ashWednesday(int year) => _plus(easter(year), -46);

  static DateTime palmSunday(int year) => _plus(easter(year), -7);

  static DateTime pentecost(int year) => _plus(easter(year), 49);

  /// The First Sunday of Advent: the Sunday falling on or between
  /// 27 November and 3 December.
  static DateTime firstSundayOfAdvent(int year) {
    final DateTime december3 = DateTime.utc(year, 12, 3);
    return _plus(december3, -(december3.weekday % 7));
  }

  /// The Baptism of the Lord, which closes Christmastide: the Sunday after
  /// 6 January. (Where Epiphany is moved to a Sunday and falls on 7 or 8
  /// January, as in the United States, the Baptism moves to the Monday
  /// after; that variant is not applied here.)
  static DateTime baptismOfTheLord(int year) {
    final DateTime january7 = DateTime.utc(year, 1, 7);
    return _plus(january7, (7 - january7.weekday) % 7);
  }

  /// Easter Sunday through Pentecost Sunday, inclusive: the days on which
  /// the Regina Caeli is prayed in place of the Angelus.
  static bool isEastertide(DateTime day) {
    final DateTime d = _date(day);
    return !d.isBefore(easter(d.year)) && !d.isAfter(pentecost(d.year));
  }

  static LiturgicalSeason seasonOf(DateTime day) {
    final DateTime d = _date(day);
    final int y = d.year;

    if (!d.isAfter(baptismOfTheLord(y))) return LiturgicalSeason.christmas;
    if (d.isBefore(ashWednesday(y))) return LiturgicalSeason.ordinary;
    if (d.isBefore(palmSunday(y))) return LiturgicalSeason.lent;
    if (d.isBefore(easter(y))) return LiturgicalSeason.holyWeek;
    if (!d.isAfter(pentecost(y))) return LiturgicalSeason.easter;
    if (d.isBefore(firstSundayOfAdvent(y))) return LiturgicalSeason.ordinary;
    if (d.isBefore(DateTime.utc(y, 12, 25))) return LiturgicalSeason.advent;
    return LiturgicalSeason.christmas;
  }

  static DateTime _date(DateTime t) => DateTime.utc(t.year, t.month, t.day);

  static DateTime _plus(DateTime d, int days) =>
      DateTime.utc(d.year, d.month, d.day + days);
}
