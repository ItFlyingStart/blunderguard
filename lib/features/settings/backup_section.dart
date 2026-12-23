import 'dart:async';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/shared_pgn.dart';
import '../../data/backup.dart';
import '../../l10n/app_localizations.dart';
import '../play/play_controller.dart';
import '../review/analysis_controller.dart';

/// Lets the player choose where to save a file. Returns false when they
/// changed their mind. Replaced in tests.
final saveFileProvider =
    Provider<Future<bool> Function(String name, Uint8List bytes)>(
      (ref) =>
          (name, bytes) async =>
              await SharedPgn.channel.invokeMethod<bool>('save', {
                'name': name,
                'bytes': bytes,
              }) ??
              false,
    );

/// Returns null when nothing was chosen. Replaced in tests.
final pickBackupProvider = Provider<Future<Uint8List?> Function()>(
  (ref) => () async {
    final file = await openFile();
    if (file == null) return null;
    if (await file.length() > maxBackupBytes) return Uint8List(0);
    return file.readAsBytes();
  },
);

class BackupSection extends ConsumerStatefulWidget {
  const BackupSection({super.key});

  @override
  ConsumerState<BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends ConsumerState<BackupSection> {
  bool _busy = false;

  /// Runs [action] and shows the message it returns, if any.
  Future<void> _run(
    Future<String?> Function(AppLocalizations l10n) action,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final message = await action(l10n);
    if (mounted) setState(() => _busy = false);
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<String?> _save(AppLocalizations l10n) async {
    try {
      final now = ref.read(clockProvider)();
      final bytes = await createBackup(ref.read(databaseProvider), now);
      final day = now.toIso8601String().substring(0, 10);
      final saved = await ref.read(saveFileProvider)(
        'blunderguard-$day.json',
        bytes,
      );
      return saved ? l10n.backupSaved : null;
    } on Exception {
      return l10n.backupSaveFailed;
    }
  }

  Future<String?> _restore(AppLocalizations l10n) async {
    try {
      final bytes = await ref.read(pickBackupProvider)();
      if (bytes == null || !mounted || !await _confirm(l10n)) return null;
      // Neither may write into the restored data.
      ref.read(analysisProvider.notifier).stop();
      await restoreBackup(ref.read(databaseProvider), bytes);
      ref.invalidate(playProvider);
      return l10n.backupRestored;
    } on Exception {
      return l10n.backupInvalid;
    }
  }

  Future<bool> _confirm(AppLocalizations l10n) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(l10n.backupConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.replace),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          title: Text(l10n.backupTitle),
          subtitle: Text(l10n.backupHelp),
        ),
        ListTile(
          enabled: !_busy,
          leading: const Icon(Icons.save_alt),
          title: Text(l10n.backupSave),
          onTap: () => unawaited(_run(_save)),
        ),
        ListTile(
          enabled: !_busy,
          leading: const Icon(Icons.restore),
          title: Text(l10n.backupRestore),
          onTap: () => unawaited(_run(_restore)),
        ),
      ],
    );
  }
}
