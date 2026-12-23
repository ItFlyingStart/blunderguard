import 'dart:async';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/async_view.dart';
import '../../app/providers.dart';
import '../../data/database.dart';
import '../../domain/pgn_import.dart';
import '../../l10n/app_localizations.dart';

/// Chooses a file and returns its contents, or null if nothing was chosen.
/// Replaced in tests.
final pickPgnProvider = Provider<Future<String?> Function()>(
  (ref) => () async {
    // Phones know no file type for PGN, so every file has to be selectable.
    final file = await openFile();
    if (file == null) return null;
    if (await file.length() > maxPgnLength) return '';
    return decodePgn(await file.readAsBytes());
  },
);

class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({this.shared, super.key});

  /// Text received from another app.
  final String? shared;

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  /// Longer texts are read in the background to keep the screen responsive.
  static const _longText = 50000;
  static const _maxNames = 8;

  final _text = TextEditingController();
  PgnImport? _found;
  String? _player;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.shared case final shared?) unawaited(_read(shared));
  }

  @override
  void didUpdateWidget(ImportScreen old) {
    super.didUpdateWidget(old);
    final shared = widget.shared;
    if (shared != null && shared != old.shared) unawaited(_read(shared));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _read(String text) async {
    _busy = true;
    final found = text.length > _longText
        ? await compute(importPgn, text)
        : importPgn(text);
    final saved = await ref
        .read(databaseProvider)
        .readSetting(SettingKey.playerName);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _found = found.games.isEmpty ? null : found;
      _error = found.games.isEmpty
          ? AppLocalizations.of(context).pgnUnreadable
          : null;
      _player = found.names.contains(saved) ? saved : null;
    });
  }

  Future<void> _openFile() async {
    final String? text;
    try {
      text = await ref.read(pickPgnProvider)();
    } on Exception {
      if (!mounted) return;
      setState(() => _error = AppLocalizations.of(context).fileUnreadable);
      return;
    }
    if (text != null && mounted) await _read(text);
  }

  Future<void> _import(PgnImport found) async {
    setState(() => _busy = true);
    final player = _player;
    final added = await ref
        .read(gamesProvider)
        .add(found.games, playerName: player);
    if (player != null) {
      await ref
          .read(databaseProvider)
          .setSetting(SettingKey.playerName, player);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).gamesAdded(added))),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.importGames)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: switch (_found) {
            final found? => _preview(l10n, found),
            null => _source(l10n),
          },
        ),
      ),
    );
  }

  List<Widget> _source(AppLocalizations l10n) => [
    Text(l10n.importHelp),
    const SizedBox(height: 16),
    TextField(
      controller: _text,
      minLines: 5,
      maxLines: 10,
      autocorrect: false,
      enableSuggestions: false,
      decoration: InputDecoration(
        labelText: l10n.pgnText,
        alignLabelWithHint: true,
        border: const OutlineInputBorder(),
        errorText: _error,
        errorMaxLines: 4,
      ),
    ),
    const SizedBox(height: 16),
    FilledButton(
      onPressed: _busy ? null : () => unawaited(_read(_text.text)),
      child: Text(l10n.readGames),
    ),
    const SizedBox(height: 8),
    OutlinedButton.icon(
      onPressed: _busy ? null : () => unawaited(_openFile()),
      icon: const Icon(Icons.folder_open),
      label: Text(l10n.openFile),
    ),
  ];

  List<Widget> _preview(AppLocalizations l10n, PgnImport found) => [
    CoachCard(
      title: l10n.gamesFound(found.games.length),
      children: [
        for (final game in found.games.take(3))
          Text(l10n.gameTitle(game.white, game.black)),
        if (found.games.length > 3) const Text('…'),
        if (found.skipped > 0) Text(l10n.gamesSkipped(found.skipped)),
      ],
    ),
    const SizedBox(height: 16),
    CoachCard(
      title: l10n.whoAreYou,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final name in {?_player, ...found.names.take(_maxNames)})
              ChoiceChip(
                label: Text(name),
                selected: _player == name,
                onSelected: (_) => setState(() => _player = name),
              ),
            ChoiceChip(
              label: Text(l10n.notSure),
              selected: _player == null,
              onSelected: (_) => setState(() => _player = null),
            ),
          ],
        ),
      ],
    ),
    const SizedBox(height: 16),
    FilledButton(
      onPressed: _busy ? null : () => unawaited(_import(found)),
      child: Text(l10n.importAction),
    ),
  ];
}
