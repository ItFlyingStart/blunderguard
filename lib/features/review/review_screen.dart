import 'package:material_ui/material_ui.dart';

import '../../app/empty_state.dart';
import '../../l10n/app_localizations.dart';

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.manage_search,
    message: AppLocalizations.of(context).reviewEmpty,
  );
}
