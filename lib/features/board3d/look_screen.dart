import 'dart:async';

import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import 'board3d_settings.dart';
import 'daylight.dart';
import 'looks.dart';

/// Pictures of every board and army to choose from.
class LookScreen extends ConsumerWidget {
  const LookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final looks = ref.watch(looksProvider).value;
    final look = ref.watch(lookProvider).value;
    void choose(Look look) => unawaited(
      ref.read(databaseProvider).setSetting(SettingKey.boardLook, '$look'),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.lookTitle)),
      body: SafeArea(
        child: looks == null || look == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const _LightChoice(),
                  ..._section(
                    context,
                    l10n.lookPlace,
                    looks.places,
                    (place) => place.picture,
                    look.place,
                    (place) => choose(look.copyWith(place: place)),
                  ),
                  ..._section(
                    context,
                    l10n.lookWhite,
                    looks.armies,
                    (army) => army.picture(Side.white),
                    look.white,
                    (army) => choose(look.copyWith(white: army)),
                  ),
                  ..._section(
                    context,
                    l10n.lookBlack,
                    looks.armies,
                    (army) => army.picture(Side.black),
                    look.black,
                    (army) => choose(look.copyWith(black: army)),
                  ),
                ],
              ),
      ),
    );
  }

  List<Widget> _section<T extends Theme3D>(
    BuildContext context,
    String title,
    List<T> themes,
    String Function(T theme) picture,
    T chosen,
    void Function(T theme) onChosen,
  ) => [
    Semantics(
      header: true,
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    ),
    const SizedBox(height: 8),
    LayoutBuilder(
      builder: (context, constraints) {
        // Two columns on a phone, and more where there is room.
        final columns = (constraints.maxWidth / 170).floor().clamp(1, 6);
        final width = (constraints.maxWidth - 12 * (columns - 1)) / columns;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final theme in themes)
              SizedBox(
                width: width,
                child: _Choice(
                  theme: theme,
                  picture: picture(theme),
                  chosen: theme == chosen,
                  onTap: () => onChosen(theme),
                ),
              ),
          ],
        );
      },
    ),
    const SizedBox(height: 24),
  ];
}

/// The time of day around the board.
class _LightChoice extends ConsumerWidget {
  const _LightChoice();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final chosen = ref.watch(dayTimeProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.dayTimeTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final time in [...DayTime.values, null])
              ChoiceChip(
                label: Text(l10n.dayTime(time?.name ?? followClock)),
                selected: chosen.hasValue && chosen.value == time,
                onSelected: (_) => unawaited(
                  ref
                      .read(databaseProvider)
                      .setSetting(
                        SettingKey.dayTime,
                        time?.name ?? followClock,
                      ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.theme,
    required this.picture,
    required this.chosen,
    required this.onTap,
  });

  final Theme3D theme;
  final String picture;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: chosen,
    child: Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: chosen ? AppColors.gold : Colors.transparent,
          width: 2.5,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 3 / 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: theme.sky,
                  ),
                ),
                child: Image.asset(
                  picture,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(theme.name(Localizations.localeOf(context))),
                  ),
                  if (chosen)
                    const Icon(
                      Icons.check_circle,
                      size: 20,
                      color: AppColors.gold,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
