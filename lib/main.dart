import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'app/bell_scheduler.dart';
import 'app/fade_route.dart';
import 'app/settings_store.dart';
import 'models/prayer_hour.dart';
import 'screens/prayer_screen.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

/// Stretches every animation by this factor, standing in for the slow
/// animations toggle in DevTools, which is unavailable whenever the app is
/// run with --no-dds. Compile-time, defaults to normal speed, so it cannot
/// reach a release build by accident.
///
///   flutter run --no-dds --dart-define=slowmo=5
const int _slowMotion = int.fromEnvironment('slowmo', defaultValue: 1);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  timeDilation = _slowMotion < 1 ? 1.0 : _slowMotion.toDouble();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  // Settings are read before the first frame so that no screen ever draws
  // with defaults and then changes under the reader.
  final SettingsStore settings = await SettingsStore.load();
  final GlobalKey<NavigatorState> navigator = GlobalKey<NavigatorState>();

  // A tapped bell opens its hour's prayer, in the form for today.
  void openHour(PrayerHour hour) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigator.currentState?.push(
        fadeRoute<void>(
          PrayerScreen(
            devotion: hour.devotion.on(DateTime.now()),
            textSize: settings.textSize,
          ),
        ),
      );
    });
  }

  final BellScheduler bells =
      BellScheduler(settings: settings, onOpenHour: openHour);

  runApp(AngelusApp(settings: settings, bells: bells, navigatorKey: navigator));

  await bells.start();
  // The three Angelus bells are on from the first launch, so ask once, on
  // the first launch, whether they may ring. After that the question is
  // only asked again when the reader switches a bell on in Settings.
  if (!settings.askedForBells) {
    await settings.markAskedForBells();
    await bells.requestPermission();
    await bells.reschedule();
  }
}

class AngelusApp extends StatelessWidget {
  const AngelusApp({
    super.key,
    required this.settings,
    this.bells,
    this.navigatorKey,
  });

  final SettingsStore settings;

  /// Absent in widget tests, which have no platform to ring on.
  final BellScheduler? bells;

  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  Widget build(BuildContext context) {
    final Widget app = MaterialApp(
      title: 'Angelus Companion',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const HomeScreen(),
    );
    final BellScheduler? scheduler = bells;
    return SettingsScope(
      store: settings,
      child: scheduler == null
          ? app
          : BellScope(scheduler: scheduler, child: app),
    );
  }
}