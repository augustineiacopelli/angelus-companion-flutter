import 'dart:async';

import 'package:flutter/material.dart';

import '../app/fade_route.dart';
import '../app/settings_store.dart';
import '../models/devotion.dart';
import '../models/devotions.dart';
import '../models/liturgical_calendar.dart';
import '../theme/app_theme.dart';
import 'prayer_screen.dart';
import 'settings_screen.dart';

/// The threshold of the app: the next hour of prayer, how long until it
/// falls, and the way into it. Beneath, a quiet line offers each devotion
/// directly, for whoever has come to pray outside the bell.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath;
  late final Timer _ticker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _breath = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
    _ticker = Timer.periodic(const Duration(seconds: 20), (Timer _) {
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    _breath.dispose();
    super.dispose();
  }

  String _until(DateTime at) {
    final Duration remaining = at.difference(_now);
    final int hours = remaining.inHours;
    final int minutes = remaining.inMinutes.remainder(60);
    final String hourWord = hours == 1 ? 'hour' : 'hours';
    final String minuteWord = minutes == 1 ? 'minute' : 'minutes';

    if (hours == 0 && minutes == 0) {
      return 'about to ring';
    }
    if (hours == 0) {
      return 'in $minutes $minuteWord';
    }
    if (minutes == 0) {
      return 'in $hours $hourWord';
    }
    return 'in $hours $hourWord and $minutes $minuteWord';
  }

  void _pray(Devotion devotion, SettingsStore settings) {
    Navigator.of(context).push(
      fadeRoute<void>(
        PrayerScreen(devotion: devotion, textSize: settings.textSize),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final SettingsStore settings = SettingsScope.of(context);
    final HourOccurrence next = settings.nextHour(_now);
    // The devotion as it will be prayed when the hour falls, so the evening
    // before Easter already names the Regina Caeli for the morning.
    final Devotion devotion = next.hour.devotion.on(next.at);
    final String bellTime = TimeOfDay.fromDateTime(next.at).format(context);

    return Scaffold(
      body: SafeArea(
        // On a tall phone the spacers share out the room and nothing
        // scrolls; on a short one, or at a large system font size, the page
        // scrolls rather than overflowing.
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints viewport) =>
              SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: viewport.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: <Widget>[
                        const Spacer(flex: 2),
                        Text('ANGELUS COMPANION', style: text.labelSmall),
                        const SizedBox(height: 14),
                        _SeasonLine(season: LiturgicalCalendar.seasonOf(_now)),
                        const Spacer(flex: 2),
                        _BreathingHalo(animation: _breath),
                        const Spacer(flex: 2),
                        Text(
                          next.hour.titleFor(devotion),
                          style: text.displaySmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          '$bellTime, ${_until(next.at)}',
                          style: text.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 36),
                        Text(
                          devotion.epigraph,
                          style: text.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                        const Spacer(flex: 3),
                        _BeginButton(
                          onPressed: () => _pray(devotion, settings),
                        ),
                        const SizedBox(height: 28),
                        _OtherDevotions(
                          devotions: <Devotion>[
                            for (final Devotion d in <Devotion>[
                              morningOffering,
                              angelus,
                              examen,
                            ])
                              d.on(_now),
                          ],
                          onPray: (Devotion d) => _pray(d, settings),
                        ),
                        const Spacer(flex: 1),
                        TextButton(
                          onPressed: () => Navigator.of(
                            context,
                          ).push(fadeRoute<void>(const SettingsScreen())),
                          child: Text('Settings', style: text.bodyMedium),
                        ),
                        const Spacer(flex: 1),
                      ],
                    ),
                  ),
                ),
              ),
        ),
      ),
    );
  }
}

/// The season of the Church year, with a small mark in its vestment color.
class _SeasonLine extends StatelessWidget {
  const _SeasonLine({required this.season});

  final LiturgicalSeason season;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ExcludeSemantics(
          child: Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: season.color.withValues(alpha: 0.8),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          season.label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 14),
        ),
      ],
    );
  }
}

/// Each devotion offered directly, as quiet text rather than buttons, so
/// the hour above remains the one clear way forward.
class _OtherDevotions extends StatelessWidget {
  const _OtherDevotions({required this.devotions, required this.onPray});

  final List<Devotion> devotions;
  final ValueChanged<Devotion> onPray;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(fontSize: 14);

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        for (int i = 0; i < devotions.length; i++) ...<Widget>[
          if (i > 0) ExcludeSemantics(child: Text('·', style: style)),
          Semantics(
            button: true,
            label: 'Pray the ${devotions[i].name}',
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onPray(devotions[i]),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: Text(devotions[i].name, style: style),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _BreathingHalo extends StatelessWidget {
  const _BreathingHalo({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? child) {
        final double t = Curves.easeInOut.transform(animation.value);
        return SizedBox(
          width: 224,
          height: 224,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Container(
                width: 180 + (t * 34),
                height: 180 + (t * 34),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[
                      AngelusColors.gold.withValues(alpha: 0.16 + (t * 0.10)),
                      AngelusColors.gold.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AngelusColors.gold.withValues(
                      alpha: 0.40 + (t * 0.25),
                    ),
                    width: 1,
                  ),
                ),
              ),
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AngelusColors.gold.withValues(
                    alpha: 0.55 + (t * 0.30),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BeginButton extends StatelessWidget {
  const _BeginButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AngelusColors.ivory,
        side: BorderSide(color: AngelusColors.gold.withValues(alpha: 0.5)),
        padding: const EdgeInsets.symmetric(horizontal: 46, vertical: 20),
        shape: const StadiumBorder(),
      ),
      child: Text('BEGIN', style: Theme.of(context).textTheme.labelLarge),
    );
  }
}
