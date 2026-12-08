# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Angelus Companion is a Flutter app that walks a user through the eight stations of the Angelus prayer and reminds them of the morning, noon, and evening bell. It is built solo, in public, with a running development journal in `BUILD_LOG.md` (dated entries, newest first). Read the most recent entries there before touching animation/motion code, navigation, or Windows tooling — the reasoning behind non-obvious decisions (and prior dead ends) is recorded there, not in code comments.

## Commands

```
flutter run                          # run on a connected device/emulator
flutter run --no-dds                 # see "DDS / hot reload" below
flutter run --dart-define=slowmo=5   # stretch all animation timing 5x for tuning (see lib/main.dart)
flutter analyze                      # static analysis (flutter_lints, package:flutter_lints/flutter.yaml)
flutter test                         # run all tests
flutter test test/widget_test.dart   # run a single test file
```

Tests live in `test/widget_test.dart` (home screen and `SettingsStore`, using `SharedPreferences.setMockInitialValues`) and `test/liturgical_calendar_test.dart`. When writing widget tests against this app's screens, use `tester.pump(duration)` rather than `tester.pumpAndSettle()` — several screens have repeating/looping animations (e.g. the home screen's breathing halo), and `pumpAndSettle` hangs forever waiting for them to finish.

### DDS / hot reload (Windows-specific)

This project has hit recurring Dart VM service / DDS connection failures on Windows. If a run fails to attach or DevFS fails to sync:

1. Check `netstat -ano | Select-String "8181"` before relaunching — if anything is bound or even in `TIME_WAIT`, Flutter will silently fall back to a random ephemeral port rather than failing loudly, and that port is often the one blocked by this machine's endpoint security.
2. Prefer relaunching on pinned alternates (`8183`/`8184`) over letting Flutter choose.
3. If DDS itself won't attach on any port, run with `--no-dds`. This costs DevTools (and thus the slow-motion animation toggle — use `--dart-define=slowmo=N` instead, see `lib/main.dart`) but hot reload, hot restart, and console output all still work.
4. `adb kill-server` / `adb start-server` fixes stale forwards left behind by a previous session (a common cause of first-run-of-the-day DevFS failures).
5. New imports require a full hot **restart** (`R`), not hot reload (`r`).

## Architecture

**Everything is a widget; there is no markup layer.** `android/`, `ios/`, etc. are real host projects, not scaffolding — treat `lib/` as the entire application.

### Motion is centralized

`lib/app/motion.dart` (`Motion` class) is the single place that declares every `Duration` and `Curve` used in the app. Nothing outside it should write a raw `Duration(...)` or reference a `Curves` constant for a *transition* — the one deliberate exception is the home screen's six-second breathing-halo loop, which is an ambient animation rather than a transition. When changing timing, edit `Motion`, not the call site.

Durations are built from a 300ms "beat": a small acknowledgement is one beat, a station-to-station change in the prayer is two, arriving at a screen is two, text receding is three. `lib/app/fade_route.dart` (`fadeRoute`) is the one page-transition builder used everywhere `Navigator.push`/`pushReplacement` is called — a slow cross-fade, deliberately not Material's default slide.

If you touch `AnimatedSwitcher` timing: `switchInCurve`/`switchOutCurve` are both anchored to `Interval(0.5, 1.0, ...)` (`Motion.depart`/`Motion.arrive`) rather than the plain curve each half would suggest. This sequences outgoing/incoming children (outgoing empties in the first half, incoming fills in the second) instead of cross-fading them on top of each other, which otherwise makes two prayer stations legible simultaneously through the middle of the change.

### Theme

`lib/theme/app_theme.dart` defines the full palette (`AngelusColors`: night/ivory/muted/gold) and a Cormorant Garamond `TextTheme` built via `google_fonts`. Screens pull colors from `AngelusColors` directly and text styles from `Theme.of(context).textTheme` (`displaySmall`, `bodyMedium`, `bodySmall`, `labelSmall`, `labelLarge` each carry a specific meaning — check `app_theme.dart` before adding a new one rather than hardcoding a style).

### Shared page shapes

- `lib/widgets/quiet_page.dart` (`QuietPage`, `Prose`, `Coda`, `PageLabel`) — the shape for any scrollable reading screen with a back arrow and title (About, Privacy).
- `lib/widgets/choice_page.dart` (`ChoicePage<T>`, `ChoiceOption<T>`) — built on `QuietPage`, for any screen offering a short list of mutually-exclusive choices (Bell voice, Text size). **Pattern to preserve**: `ChoicePage` holds its own selection state and calls `onSelected` immediately on every tap, rather than returning a value via `Navigator.pop(result)`. A pushed route does not rebuild when the pushing screen's `setState` runs, so passing the value back down would freeze the checkmark; and popping-with-a-result only covers the back arrow, not the hardware back button or edge-swipe gesture (which return `null`). Reporting upward makes all three exit paths behave identically. Follow this pattern for any new picker.

### Prayer flow and navigation

- `lib/models/devotion.dart` — `Devotion` (id, name, epigraph, `List<PrayerStep>`, `Closing`, optional `eastertideForm`) and `PrayerStep` (`label`, optional `rubric`, `versicle`/`response` pair, `body`). Use `devotion.on(day)` wherever the season matters; it returns the Regina Caeli for the Angelus from Easter Sunday through Pentecost.
- `lib/models/devotions.dart` — the texts: `angelus`, `reginaCaeli`, `morningOffering`, `examen`. Traditional English (thee/thou) throughout.
- `lib/models/prayer_hour.dart` — `PrayerHour`, the five hours of the day (three fixed Angelus hours, plus a movable Morning Offering and Examen), each with its devotion, default time, and season-neutral notification text. It imports devotions with a `texts.` prefix because the enum values share names with the devotion constants.
- `lib/models/liturgical_calendar.dart` — Easter computus and season boundaries; unit-tested in `test/liturgical_calendar_test.dart`.
- `lib/screens/prayer_screen.dart` — tap or horizontal swipe advances/retreats through stations; on the last station it replaces itself with the completion screen.
- `lib/screens/completion_screen.dart` is reached via `Navigator.pushReplacement`, not `push`. This is deliberate: the prayer route is disposed at the transition, so the system back button, the edge-swipe gesture, and the completion screen's own RETURN button all land on home instead of back on the finished prayer. If you add a new terminal screen in a flow, replicate `pushReplacement` rather than `push` unless you specifically want the previous screen still reachable by going back.
- Corollary bug to know about: don't resolve `Navigator.of(context)` lazily inside a callback that fires after a `pushReplacement` — the pushing route's `State` is unmounted by then. Resolve the `NavigatorState` once up front and close over that instead (see `_PrayerScreenState._finish`).
- `lib/models/settings_options.dart` — `BellVoice` and `PrayerTextSize` are enhanced enums carrying their own display copy (and, for text size, a scale multiplier) as fields, rather than switching on the enum elsewhere.

### State and persistence

`lib/app/settings_store.dart` (`SettingsStore`) wraps `shared_preferences`, is loaded in `main()` before `runApp`, and is provided by `SettingsScope` (an `InheritedNotifier`); read it with `SettingsScope.of(context)`. Setters write through and notify. Pickers still follow the `ChoicePage` report-upward pattern, with `onSelected` pointed at a store setter.

### Bells (notifications)

`lib/app/bell_scheduler.dart` (`BellScheduler`) listens to the store and reschedules every bell on any change: one daily repeating `zonedSchedule` per hour whose bell is on, payload = `PrayerHour.id`. Android channels are per bell voice and vibrate setting (`bell_solesmes_vibrate`, ...) because channel sound is immutable; the sounds are copies of `assets/audio/*.wav` in `android/app/src/main/res/raw`, so replacing a recording means replacing both. Exact timing depends on the user granting `SCHEDULE_EXACT_ALARM`; otherwise alarms are inexact. `flutter_local_notifications` 23 requires compileSdk 37, AGP 9.1.1 and Gradle 9.3.1. Widget tests build `AngelusApp` without a scheduler, so no platform channel is touched.

### Accessibility

Instructional copy that fades to nothing (e.g. prayer screen's "tap to continue") should be wrapped in `ExcludeSemantics` once invisible — screen readers were observed reading fully-transparent hint text aloud. Choice rows use `Semantics(button: true, selected: ...)` rather than relying on a Material radio/checkbox for selected-state announcement.

## External Data Fetching

- DO NOT use MCP servers for fetching web content or API data.
- For all web-based lookups, use the CLI command: `curl -sL [URL]`.
