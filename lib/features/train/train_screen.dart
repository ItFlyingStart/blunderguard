import 'package:material_ui/material_ui.dart';

import '../../app/empty_state.dart';
import '../../l10n/app_localizations.dart';

class TrainScreen extends StatelessWidget {
  const TrainScreen({super.key});

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.school_outlined,
    message: AppLocalizations.of(context).trainEmpty,
  );
}
