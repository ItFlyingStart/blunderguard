import 'package:material_ui/material_ui.dart';

import 'artwork.dart';

/// Placeholder for a section that has no content yet.
class EmptyState extends StatelessWidget {
  const EmptyState({required this.message, this.icon, this.artwork, super.key})
    : assert((icon == null) != (artwork == null));

  final IconData? icon;
  final Artwork? artwork;
  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          if (artwork case final artwork?)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Vignette(artwork),
            )
          else
            Icon(icon, size: 56, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    ),
  );
}
