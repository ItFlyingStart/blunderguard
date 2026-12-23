import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';

/// The end of a training session.
class SessionResult extends StatelessWidget {
  const SessionResult(this.score, {super.key});

  final String score;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          spacing: 16,
          children: [
            const Icon(
              Icons.emoji_events_outlined,
              size: 72,
              color: AppColors.gold,
            ),
            Text(
              l10n.sessionDone,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(score, textAlign: TextAlign.center),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.backHome),
            ),
          ],
        ),
      ),
    );
  }
}
