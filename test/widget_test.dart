import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:angelus_companion/app/settings_store.dart';
import 'package:angelus_companion/main.dart';
import 'package:angelus_companion/models/prayer_hour.dart';
import 'package:angelus_companion/models/settings_options.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  testWidgets('home screen renders the title and the begin control',
      (WidgetTester tester) async {
    final SettingsStore settings = await SettingsStore.load();
    await tester.pumpWidget(AngelusApp(settings: settings));
    await tester.pump(const Duration(milliseconds: 120));

    expect(find.text('ANGELUS COMPANION'), findsOneWidget);
    expect(find.text('BEGIN'), findsOneWidget);
    expect(find.text('Examen'), findsOneWidget);
  });

  group('SettingsStore', () {
    test('starts from the defaults', () async {
      final SettingsStore s = await SettingsStore.load();
      expect(s.bellOn(PrayerHour.noonAngelus), isTrue);
      expect(s.bellOn(PrayerHour.examen), isFalse);
      expect(s.bellVoice, BellVoice.solesmes);
      expect(s.textSize, PrayerTextSize.medium);
    });

    test('survives a reload', () async {
      final SettingsStore first = await SettingsStore.load();
      await first.setBellOn(PrayerHour.examen, true);
      await first.setBellVoice(BellVoice.village);
      await first.setTextSize(PrayerTextSize.large);

      final SettingsStore second = await SettingsStore.load();
      expect(second.bellOn(PrayerHour.examen), isTrue);
      expect(second.bellVoice, BellVoice.village);
      expect(second.textSize, PrayerTextSize.large);
    });

    test('keeps the Angelus hours on home even when silenced', () async {
      final SettingsStore s = await SettingsStore.load();
      await s.setBellOn(PrayerHour.noonAngelus, false);
      final HourOccurrence next = s.nextHour(DateTime(2027, 1, 12, 9, 30));
      expect(next.hour, PrayerHour.noonAngelus);
    });

    test('skips an Examen that is turned off, then finds it once on',
        () async {
      final SettingsStore s = await SettingsStore.load();
      final DateTime evening = DateTime(2027, 1, 12, 19);
      expect(s.nextHour(evening).hour, PrayerHour.morningAngelus);
      await s.setBellOn(PrayerHour.examen, true);
      expect(s.nextHour(evening).hour, PrayerHour.examen);
    });
  });
}
