import 'dart:async';

import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import 'army_stage.dart';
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
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.lookTitle),
          actions: [
            if (looks != null && look != null && look != looks.standard)
              IconButton(
                tooltip: l10n.lookReset,
                onPressed: () => choose(looks.standard),
                icon: const Icon(Icons.restart_alt),
              ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.lookPlace),
              Tab(text: l10n.white),
              Tab(text: l10n.black),
            ],
          ),
        ),
        body: SafeArea(
          child: looks == null || look == null
              ? const Center(child: CircularProgressIndicator())
              : TabBarView(
                  children: [
                    _Choices(
                      themes: looks.places,
                      picture: (place) => place.picture,
                      chosen: look.place,
                      onChosen: (place) => choose(look.copyWith(place: place)),
                      top: const Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [_Turn3dOn(), _LightChoice()],
                      ),
                    ),
                    for (final side in Side.values)
                      _Choices(
                        themes: looks.armies,
                        picture: (army) => army.picture(side),
                        chosen: look.army(side),
                        onChosen: (army) => choose(look.withArmy(side, army)),
                        onDetails: (army) => _details(
                          context,
                          army,
                          side,
                          look,
                          () => choose(look.withArmy(side, army)),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }

  void _details(
    BuildContext context,
    Army army,
    Side side,
    Look look,
    VoidCallback onChosen,
  ) => unawaited(
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => ArmyDetails(
        army: army,
        side: side,
        spare: look.spare,
        chosen: look.army(side) == army,
        onChosen: () {
          onChosen();
          Navigator.pop(context);
        },
      ),
    ),
  );
}

/// An army from close by, before choosing it.
class ArmyDetails extends StatefulWidget {
  const ArmyDetails({
    required this.army,
    required this.side,
    required this.spare,
    required this.chosen,
    required this.onChosen,
    super.key,
  });

  final Army army;
  final Side side;
  final Army spare;
  final bool chosen;
  final VoidCallback onChosen;

  @override
  State<ArmyDetails> createState() => _ArmyDetailsState();
}

class _ArmyDetailsState extends State<ArmyDetails> {
  final _stage = GlobalKey<ArmyStageState>();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final texts = Theme.of(context).textTheme;
    final name = widget.army.name(Localizations.localeOf(context));
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(name, style: texts.titleLarge, textAlign: TextAlign.center),
          Text(
            widget.side == Side.white ? l10n.lookWhite : l10n.lookBlack,
            style: texts.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          AspectRatio(
            aspectRatio: 1.15,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: widget.army.sky,
                ),
              ),
              child: ArmyStage(
                key: _stage,
                army: widget.army,
                side: widget.side,
                spare: widget.spare,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.lookTurn,
            style: texts.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _stage.currentState?.showMove(),
            icon: const Icon(Icons.play_arrow),
            label: Text(l10n.lookMove),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: widget.chosen ? null : widget.onChosen,
            icon: const Icon(Icons.check),
            label: Text(widget.chosen ? l10n.lookChosen : l10n.lookChoose),
          ),
        ],
      ),
    );
  }
}

/// Cards with pictures, in two columns on a phone.
class _Choices<T extends Theme3D> extends StatelessWidget {
  const _Choices({
    required this.themes,
    required this.picture,
    required this.chosen,
    required this.onChosen,
    this.onDetails,
    this.top,
    super.key,
  });

  final List<T> themes;
  final String Function(T theme) picture;
  final T chosen;
  final void Function(T theme) onChosen;
  final void Function(T theme)? onDetails;
  final Widget? top;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      ?top,
      LayoutBuilder(
        builder: (context, constraints) {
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
                    onDetails: switch (onDetails) {
                      final show? => () => show(theme),
                      null => null,
                    },
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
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
    this.onDetails,
  });

  final Theme3D theme;
  final String picture;
  final bool chosen;
  final VoidCallback onTap;
  final VoidCallback? onDetails;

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
              padding: EdgeInsets.fromLTRB(
                12,
                onDetails == null ? 8 : 0,
                onDetails == null ? 8 : 0,
                onDetails == null ? 10 : 0,
              ),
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
                  if (onDetails case final show?)
                    IconButton(
                      tooltip: AppLocalizations.of(
                        context,
                      ).lookCloser(theme.name(Localizations.localeOf(context))),
                      onPressed: show,
                      icon: const Icon(Icons.threed_rotation),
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

/// Offers the 3D board while it is off, because nothing here shows without it.
class _Turn3dOn extends ConsumerWidget {
  const _Turn3dOn();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (ref.watch(board3dProvider).value ?? true) {
      return const SizedBox.shrink();
    }
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(l10n.board3d),
      subtitle: Text(l10n.lookFlat),
      value: false,
      onChanged: (on) =>
          unawaited(ref.read(board3dProvider.notifier).choose(on: on)),
    );
  }
}
