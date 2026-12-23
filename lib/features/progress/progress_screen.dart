import 'package:material_ui/material_ui.dart';

import '../../app/empty_state.dart';
import '../../l10n/app_localizations.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.bar_chart,
    message: AppLocalizations.of(context).progressEmpty,
  );
}
