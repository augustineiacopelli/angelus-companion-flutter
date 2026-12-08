import 'package:flutter/material.dart';

import '../app/fade_route.dart';
import '../theme/app_theme.dart';
import 'about_screen.dart';
import 'privacy_screen.dart';

import '../app/bell_scheduler.dart';
import '../app/settings_store.dart';
import '../models/prayer_hour.dart';
import 'bell_screen.dart';
import 'text_size_screen.dart';

/// Every setting reads from and writes straight to the [SettingsStore], so
/// a change is saved the moment it is made and there is nothing to confirm
/// on the way out.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _chooseTime(
    BuildContext context,
    SettingsStore settings,
    PrayerHour hour,
  ) async {
    final TimeOfDay? chosen = await showTimePicker(
      context: context,
      initialTime: settings.timeOf(hour),
      helpText: hour.settingsLabel.toUpperCase(),
    );
    if (chosen != null) {
      await settings.setTimeOf(hour, chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final SettingsStore settings = SettingsScope.of(context);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(28, 12, 28, 64),
          children: <Widget>[
            Row(
              children: <Widget>[
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.arrow_back,
                        size: 20, color: AngelusColors.muted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Settings', style: text.displaySmall),
            const SizedBox(height: 48),
            const _SectionHeader('THE BELLS'),
            for (final PrayerHour hour in settings.hoursInOrder)
              _SwitchRow(
                title: hour.settingsLabel,
                detail: settings.timeOf(hour).format(context),
                onTapDetail: hour.adjustable
                    ? () => _chooseTime(context, settings, hour)
                    : null,
                value: settings.bellOn(hour),
                onChanged: (bool v) {
                  settings.setBellOn(hour, v);
                  // Turning a bell on is the natural moment to ask whether
                  // it may ring; the system ignores the ask once granted.
                  if (v) BellScope.maybeOf(context)?.requestPermission();
                },
              ),
            const SizedBox(height: 40),
            const _SectionHeader('SOUND'),
            _NavRow(
              title: 'Bell',
              detail: settings.bellVoice.label,
              onTap: () => Navigator.of(context).push(
                fadeRoute<void>(
                  BellScreen(
                    selected: settings.bellVoice,
                    onSelected: settings.setBellVoice,
                  ),
                ),
              ),
            ),
            _SwitchRow(
              title: 'Vibrate',
              value: settings.vibrate,
              onChanged: settings.setVibrate,
            ),
            const SizedBox(height: 40),
            const _SectionHeader('PRAYER'),
            _NavRow(
              title: 'Text size',
              detail: settings.textSize.label,
              onTap: () => Navigator.of(context).push(
                fadeRoute<void>(
                  TextSizeScreen(
                    selected: settings.textSize,
                    onSelected: settings.setTextSize,
                  ),
                ),
              ),
            ),
            _SwitchRow(
              title: 'Keep screen awake',
              value: settings.keepAwake,
              onChanged: settings.setKeepAwake,
            ),
            const SizedBox(height: 40),
            const _SectionHeader('ABOUT'),
            _NavRow(
              title: 'About Angelus Companion',
              onTap: () => Navigator.of(context).push(
                fadeRoute<void>(const AboutScreen()),
              ),
            ),
            _NavRow(
              title: 'Privacy',
              onTap: () => Navigator.of(context).push(
                fadeRoute<void>(const PrivacyScreen()),
              ),
            ),
            const _NavRow(title: 'Version', detail: '1.0.0'),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Text(title, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.detail,
    this.onTapDetail,
  });

  final String title;
  final String? detail;

  /// When set, the title and detail become tappable, for an hour whose time
  /// the reader can move. The detail is underlined faintly to say so.
  final VoidCallback? onTapDetail;

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Semantics(
              button: onTapDetail != null,
              hint: onTapDetail != null ? 'Change the time' : null,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTapDetail,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style:
                          text.bodyMedium?.copyWith(color: AngelusColors.ivory),
                    ),
                    if (detail != null) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        detail!,
                        style: text.bodySmall?.copyWith(
                          fontSize: 14,
                          decoration: onTapDetail != null
                              ? TextDecoration.underline
                              : null,
                          decorationColor:
                              AngelusColors.muted.withValues(alpha: 0.4),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            thumbColor: WidgetStateProperty.resolveWith<Color>(
              (Set<WidgetState> states) =>
                  states.contains(WidgetState.selected)
                      ? AngelusColors.night
                      : AngelusColors.muted,
            ),
            trackColor: WidgetStateProperty.resolveWith<Color>(
              (Set<WidgetState> states) =>
                  states.contains(WidgetState.selected)
                      ? AngelusColors.gold
                      : Colors.transparent,
            ),
            trackOutlineColor:
                WidgetStateProperty.all<Color>(AngelusColors.muted),
          ),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({required this.title, this.detail, this.onTap});

  final String title;
  final String? detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                title,
                style: text.bodyMedium?.copyWith(color: AngelusColors.ivory),
              ),
            ),
            if (detail != null)
              Text(detail!, style: text.bodySmall?.copyWith(fontSize: 14)),
            if (onTap != null) ...<Widget>[
              const SizedBox(width: 12),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: AngelusColors.muted.withValues(alpha: 0.6),
              ),
            ],
          ],
        ),
      ),
    );
  }
}