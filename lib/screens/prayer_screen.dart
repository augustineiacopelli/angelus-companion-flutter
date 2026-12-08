import 'package:flutter/material.dart';

import '../app/fade_route.dart';
import '../app/motion.dart';
import '../models/devotion.dart';
import '../models/settings_options.dart';
import '../theme/app_theme.dart';
import 'completion_screen.dart';

/// Walks through one [Devotion], a station at a time. Tap or swipe left to
/// advance, swipe right to go back. On the last station the prayer replaces
/// itself with the completion, so nothing behind it can be returned to.
class PrayerScreen extends StatefulWidget {
  const PrayerScreen({
    super.key,
    required this.devotion,
    this.textSize = PrayerTextSize.medium,
  });

  final Devotion devotion;
  final PrayerTextSize textSize;

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  int _index = 0;
  bool _finishing = false;

  List<PrayerStep> get _steps => widget.devotion.steps;

  void _advance() {
    if (_finishing) return;
    if (_index < _steps.length - 1) {
      setState(() => _index++);
    } else {
      _finish();
    }
  }

  void _retreat() {
    if (_finishing) return;
    if (_index > 0) {
      setState(() => _index--);
    }
  }

  /// Replace the prayer with the completion. The prayer is over; every
  /// backward path from here belongs on home.
  ///
  /// The navigator is resolved once and held, rather than looked up again
  /// inside the callback. `pushReplacement` disposes this route, so by the
  /// time RETURN is pressed this State is unmounted and its context is
  /// defunct; the NavigatorState outlives both routes and is safe to keep.
  void _finish() {
    setState(() => _finishing = true);
    final NavigatorState navigator = Navigator.of(context);
    navigator.pushReplacement<void, void>(
      fadeRoute<void>(
        CompletionScreen(
          closing: widget.devotion.closing,
          onReturn: () => navigator.pop(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hintVisible = _index == 0;

    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _advance,
        onHorizontalDragEnd: (DragEndDetails details) {
          final double velocity = details.primaryVelocity ?? 0;
          if (velocity < -100) {
            _advance();
          } else if (velocity > 100) {
            _retreat();
          }
        },
        child: SafeArea(
          child: Column(
            children: <Widget>[
              _TopBar(
                onClose: () => Navigator.of(context).pop(),
                index: _index,
                count: _steps.length,
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: Motion.passage,
                  switchInCurve: Motion.arrive,
                  switchOutCurve: Motion.depart,
                  child: _StepView(
                    key: ValueKey<int>(_index),
                    step: _steps[_index],
                    scale: widget.textSize.scale,
                  ),
                ),
              ),
              ExcludeSemantics(
                excluding: !hintVisible,
                child: AnimatedOpacity(
                  opacity: hintVisible ? 1 : 0,
                  duration: Motion.recede,
                  curve: Motion.both,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 40),
                    child: Text(
                      'tap to continue',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(fontSize: 13),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.onClose,
    required this.index,
    required this.count,
  });

  final VoidCallback onClose;
  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: <Widget>[
          GestureDetector(
            onTap: onClose,
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.close, size: 20, color: AngelusColors.muted),
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List<Widget>.generate(count, (int i) {
                // One beat, and deliberately faster than the passage. With a
                // sequenced switch nothing happens to the text for the first
                // half of the change, so the tick is the only immediate
                // acknowledgement that the tap was heard.
                return AnimatedContainer(
                  duration: Motion.mark,
                  curve: Motion.enter,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  height: 2,
                  width: 14,
                  color: i <= index
                      ? AngelusColors.gold
                      : AngelusColors.muted.withValues(alpha: 0.25),
                );
              }),
            ),
          ),
          const SizedBox(width: 36),
        ],
      ),
    );
  }
}

class _StepView extends StatelessWidget {
  const _StepView({super.key, required this.step, required this.scale});

  final PrayerStep step;

  /// The reader's text size multiplier, applied to everything but the label.
  final double scale;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final TextStyle prayer = text.bodyMedium!.copyWith(
      color: AngelusColors.ivory,
      fontSize: text.bodyMedium!.fontSize! * scale,
    );
    final TextStyle answer = text.bodySmall!.copyWith(
      color: AngelusColors.gold,
      fontSize: text.bodySmall!.fontSize! * scale,
    );
    final TextStyle rubric = text.bodySmall!.copyWith(
      fontSize: text.bodySmall!.fontSize! * scale,
    );

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(step.label, style: text.labelSmall),
            const SizedBox(height: 48),
            if (step.rubric != null) ...<Widget>[
              Text(step.rubric!, textAlign: TextAlign.center, style: rubric),
              const SizedBox(height: 28),
            ],
            if (step.versicle != null) ...<Widget>[
              Text(step.versicle!, textAlign: TextAlign.center, style: prayer),
              const SizedBox(height: 28),
              Text(step.response!, textAlign: TextAlign.center, style: answer),
            ],
            if (step.versicle != null && step.body != null)
              const SizedBox(height: 28),
            if (step.body != null)
              Text(step.body!, textAlign: TextAlign.center, style: prayer),
          ],
        ),
      ),
    );
  }
}
