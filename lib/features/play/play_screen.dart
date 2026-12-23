import 'package:material_ui/material_ui.dart';

import '../../app/empty_state.dart';
import '../../l10n/app_localizations.dart';

class PlayScreen extends StatelessWidget {
  const PlayScreen({super.key});

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.sports_esports_outlined,
    message: AppLocalizations.of(context).playEmpty,
  );
}
