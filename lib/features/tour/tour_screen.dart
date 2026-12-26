import 'dart:async';
import 'dart:math';

import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/artwork.dart';
import '../../app/async_view.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../board/game_board.dart';
import '../sound/sounds.dart';

/// Whether the player has seen the tour or does not want it.
final tourSeenProvider = StreamProvider<bool>(
  (ref) => ref
      .watch(databaseProvider)
      .watchSetting(SettingKey.tour)
      .map((saved) => saved != null),
);

Future<void> _markSeen(WidgetRef ref) =>
    ref.read(databaseProvider).setSetting(SettingKey.tour, 'seen');

/// Offers the tour until it was seen or refused.
class TourCard extends ConsumerWidget {
  const TourCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(tourSeenProvider).value ?? true) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: CoachCard(
        title: l10n.tourOfferTitle,
        children: [
          Text(l10n.tourOffer),
          OutlinedButton.icon(
            onPressed: () => unawaited(context.push(Routes.tour)),
            icon: const Icon(Icons.explore_outlined),
            label: Text(l10n.tourStart),
          ),
          TextButton(
            onPressed: () => unawaited(_markSeen(ref)),
            child: Text(l10n.tourNoThanks),
          ),
        ],
      ),
    );
  }
}

/// Shows what the app can do, one page at a time.
class TourScreen extends ConsumerStatefulWidget {
  const TourScreen({super.key});

  @override
  ConsumerState<TourScreen> createState() => _TourScreenState();
}

class _TourScreenState extends ConsumerState<TourScreen> {
  final _pages = PageController();
  int _page = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_markSeen(ref));
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int page) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(page);
    } else {
      unawaited(
        _pages.animateToPage(
          page,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = [
      _TourPage(
        artwork: Artwork.home,
        words: l10n.tagline,
        text: l10n.tourWelcome,
        lines: [
          (Icons.wifi_off, l10n.tourOffline, AppColors.sky),
          (Icons.replay, l10n.tourMemory, AppColors.emerald),
        ],
      ),
      const _TryPage(),
      _TourPage(
        artwork: Artwork.topics,
        words: l10n.navTrain,
        text: l10n.tourTrain,
        lines: [
          (Icons.abc, l10n.tourNotation, AppColors.sky),
          (Icons.menu_book, l10n.tourLessons, AppColors.emerald),
          (Icons.extension, l10n.tourTopics, AppColors.gold),
          (Icons.repeat, l10n.tourWoodpecker, AppColors.flame),
          (Icons.visibility, l10n.tourAhead, AppColors.sky),
          (Icons.emoji_events, l10n.tourChampions, AppColors.gold),
        ],
      ),
      _TourPage(
        artwork: Artwork.play,
        words: l10n.navPlay,
        text: l10n.tourPlay,
        lines: [
          (Icons.view_in_ar, l10n.tour3d, AppColors.gold),
          (Icons.touch_app_outlined, l10n.tour3dHow, AppColors.sky),
        ],
        look: (l10n.lookTitle, Routes.look),
      ),
      _TourPage(
        artwork: Artwork.review,
        words: l10n.navReview,
        text: l10n.tourReview,
        lines: [
          (Icons.file_download_outlined, l10n.tourImport, AppColors.sky),
          (Icons.track_changes, l10n.tourMistakes, AppColors.flame),
        ],
      ),
      _TourPage(
        artwork: Artwork.progress,
        words: l10n.navProgress,
        text: l10n.tourProgress,
        lines: [
          (Icons.music_note_outlined, l10n.tourSound, AppColors.gold),
          (Icons.save_outlined, l10n.tourBackup, AppColors.emerald),
        ],
        look: (l10n.soundTitle, Routes.sound),
      ),
      _TourPage(
        artwork: Artwork.home,
        words: l10n.planTitle,
        text: l10n.tourPlan,
        lines: [(Icons.explore_outlined, l10n.tourAgain, AppColors.sky)],
        look: (l10n.planTitle, Routes.plan),
      ),
    ];
    final last = _page == pages.length - 1;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tourTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (page) => setState(() => _page = page),
                children: pages,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                spacing: 8,
                children: [
                  Text(l10n.tourPage(_page + 1, pages.length)),
                  Row(
                    spacing: 12,
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _page == 0 ? null : () => _go(_page - 1),
                          child: Text(l10n.backHome),
                        ),
                      ),
                      Expanded(
                        child: FilledButton(
                          onPressed: last
                              ? () => context.pop()
                              : () => _go(_page + 1),
                          child: Text(last ? l10n.finish : l10n.next),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TourPage extends StatelessWidget {
  const _TourPage({
    required this.artwork,
    required this.words,
    required this.text,
    required this.lines,
    this.look,
  });

  final Artwork artwork;
  final String words;
  final String text;
  final List<(IconData, String, Color)> lines;

  /// The name and route of a screen to look at during the tour.
  final (String, String)? look;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      PictureBanner(artwork, words),
      const SizedBox(height: 16),
      Text(text, style: Theme.of(context).textTheme.bodyLarge),
      const SizedBox(height: 16),
      for (final (icon, text, color) in lines) ...[
        IconLine(icon, text, color: color),
        const SizedBox(height: 12),
      ],
      if (look case (final name, final route))
        OutlinedButton(
          onPressed: () => unawaited(context.push(route)),
          child: Text(AppLocalizations.of(context).tourLook(name)),
        ),
    ],
  );
}

/// A first exercise, to learn how a move is made.
class _TryPage extends ConsumerStatefulWidget {
  const _TryPage();

  @override
  ConsumerState<_TryPage> createState() => _TryPageState();
}

class _TryPageState extends ConsumerState<_TryPage>
    with AutomaticKeepAliveClientMixin {
  static final _start = Chess.fromSetup(
    Setup.parseFen('6k1/5ppp/8/8/8/8/5PPP/R5K1 w - - 0 1'),
  );

  Position _position = _start;
  Move? _move;
  bool _wrong = false;

  @override
  bool get wantKeepAlive => true;

  void _onMove(Move move) {
    final after = _position.play(move);
    setState(() {
      _wrong = !after.isCheckmate;
      if (_wrong) return;
      _position = after;
      _move = move;
    });
    if (_wrong) ref.read(soundsProvider.notifier).effect(SoundEffect.wrong);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final solved = _move != null;
    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.tourTryTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(
              solved
                  ? l10n.tourTrySolved
                  : _wrong
                  ? l10n.tourTryWrong
                  : l10n.tourTry,
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: GameBoard(
              position: _position,
              lastMove: _move,
              orientation: Side.white,
              size: min(
                constraints.maxWidth - 32,
                max(200, constraints.maxHeight * 0.65),
              ),
              onMove: solved ? null : _onMove,
            ),
          ),
        ],
      ),
    );
  }
}
