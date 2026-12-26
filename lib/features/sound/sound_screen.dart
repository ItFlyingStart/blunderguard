import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import 'sound_settings.dart';
import 'sounds.dart';

/// Volumes, and which music to play.
class SoundScreen extends ConsumerWidget {
  const SoundScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings =
        ref.watch(soundSettingsProvider).value ?? const SoundSettings();
    final playing = ref.watch(soundsProvider);
    final sounds = ref.read(soundsProvider.notifier);
    void change(SoundSettings settings) => unawaited(
      ref.read(databaseProvider).setSetting(SettingKey.sound, '$settings'),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.soundTitle)),
      body: SafeArea(
        child: RadioGroup<MusicChoice>(
          groupValue: settings.choice,
          onChanged: (choice) => change(settings.copyWith(choice: choice)),
          child: ListView(
            children: [
              SwitchListTile(
                title: Text(l10n.soundOn),
                value: settings.on,
                onChanged: (on) => change(settings.copyWith(on: on)),
              ),
              if (settings.on) ...[
                _Volume(
                  title: l10n.soundEffects,
                  value: settings.effects,
                  onChanged: (value) =>
                      change(settings.copyWith(effects: value)),
                ),
                _Volume(
                  title: l10n.soundPlaces,
                  help: l10n.soundPlacesHelp,
                  value: settings.surroundings,
                  onChanged: (value) =>
                      change(settings.copyWith(surroundings: value)),
                ),
                _Volume(
                  title: l10n.soundMusic,
                  value: settings.music,
                  onChanged: (value) => change(settings.copyWith(music: value)),
                ),
                const Divider(),
                for (final choice in MusicChoice.values) ...[
                  RadioListTile<MusicChoice>(
                    value: choice,
                    title: Text(l10n.musicChoice(choice.name)),
                    subtitle: choice == MusicChoice.none
                        ? null
                        : Text(l10n.musicMood(choice.name)),
                  ),
                  if (choice == settings.choice && choice != MusicChoice.none)
                    ..._tracks(l10n, settings, change, playing, sounds),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Iterable<Widget> _tracks(
    AppLocalizations l10n,
    SoundSettings settings,
    void Function(SoundSettings settings) change,
    Track? playing,
    Sounds sounds,
  ) => [
    for (final track in settings.choice.tracks)
      Semantics(
        selected: track == playing,
        child: ListTile(
          contentPadding: const EdgeInsets.only(left: 56, right: 24),
          leading: Icon(
            track == playing ? Icons.graphic_eq : Icons.play_arrow_outlined,
            color: track == playing ? AppColors.gold : null,
          ),
          title: Text(track.title),
          onTap: settings.music == 0 ? null : () => sounds.play(track),
        ),
      ),
    Padding(
      padding: const EdgeInsets.fromLTRB(56, 4, 16, 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilterChip(
            label: Text(l10n.musicShuffle),
            selected: settings.shuffle,
            onSelected: (on) => change(settings.copyWith(shuffle: on)),
          ),
          FilterChip(
            label: Text(l10n.musicRepeat),
            selected: settings.repeat,
            onSelected: (on) => change(settings.copyWith(repeat: on)),
          ),
          ActionChip(label: Text(l10n.musicNext), onPressed: sounds.next),
        ],
      ),
    ),
  ];
}

class _Volume extends StatefulWidget {
  const _Volume({
    required this.title,
    required this.value,
    required this.onChanged,
    this.help,
  });

  final String title;
  final String? help;
  final double value;
  final void Function(double value) onChanged;

  @override
  State<_Volume> createState() => _VolumeState();
}

class _VolumeState extends State<_Volume> {
  /// Where the thumb is while it is being dragged.
  double? _dragged;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(widget.title),
    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.help case final help?) Text(help),
        Slider(
          value: _dragged ?? widget.value,
          divisions: 10,
          semanticFormatterCallback: (value) =>
              '${widget.title}: ${(value * 100).round()}%',
          onChanged: (value) => setState(() => _dragged = value),
          onChangeEnd: (value) {
            setState(() => _dragged = null);
            widget.onChanged(value);
          },
        ),
      ],
    ),
  );
}
