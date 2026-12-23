import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'router.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      (Icons.home_outlined, l10n.navHome),
      (Icons.school_outlined, l10n.navTrain),
      (Icons.sports_esports_outlined, l10n.navPlay),
      (Icons.manage_search, l10n.navReview),
      (Icons.bar_chart, l10n.navProgress),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          shell.currentIndex == 0
              ? 'BlunderGuard'
              : items[shell.currentIndex].$2,
        ),
        actions: [
          IconButton(
            onPressed: () => context.push(Routes.settings),
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settingsTitle,
          ),
        ],
      ),
      body: SafeArea(child: shell),
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (index) =>
            shell.goBranch(index, initialLocation: index == shell.currentIndex),
        destinations: [
          for (final (icon, label) in items)
            NavigationDestination(icon: Icon(icon), label: label),
        ],
      ),
    );
  }
}
