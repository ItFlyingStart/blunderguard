import 'package:flutter/services.dart';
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
              ? 'Blunder Guard'
              : items[shell.currentIndex].$2,
        ),
        actions: [
          PopupMenuButton<void>(
            itemBuilder: (_) => [
              PopupMenuItem(
                onTap: () => context.push(Routes.settings),
                child: _MenuLine(Icons.settings_outlined, l10n.settingsTitle),
              ),
              PopupMenuItem(
                onTap: () => context.push(Routes.sound),
                child: _MenuLine(Icons.music_note_outlined, l10n.soundTitle),
              ),
              PopupMenuItem(
                onTap: () => context.push(Routes.plan),
                child: _MenuLine(
                  Icons.event_available_outlined,
                  l10n.planTitle,
                ),
              ),
              PopupMenuItem(
                onTap: () => context.push(Routes.tour),
                child: _MenuLine(Icons.explore_outlined, l10n.tourTitle),
              ),
              // Games and exercises are saved as they go, so nothing is lost.
              PopupMenuItem(
                onTap: SystemNavigator.pop,
                child: _MenuLine(Icons.close, l10n.closeApp),
              ),
            ],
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

class _MenuLine extends StatelessWidget {
  const _MenuLine(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      Icon(icon),
      Flexible(child: Text(text)),
    ],
  );
}
