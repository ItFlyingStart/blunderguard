import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// The picture at the top of the home screen, with the tagline on it.
/// The picture is made by `art/render_hero.py`.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tagline = AppLocalizations.of(context).tagline;
    return LayoutBuilder(
      builder: (context, constraints) => ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: min(
            constraints.maxWidth * 9 / 16,
            max(160, MediaQuery.sizeOf(context).height * 0.4),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // On a wide screen the picture keeps its shape, on the right.
              Align(
                alignment: Alignment.centerRight,
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    // Keeps the words readable, and hides the picture's edge.
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          theme.colorScheme.surface,
                          theme.colorScheme.surface.withValues(alpha: 0),
                        ],
                        stops: const [0.05, 0.65],
                      ),
                    ),
                    child: Image.asset(
                      'assets/images/home_hero.webp',
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
              FractionallySizedBox(
                widthFactor: 0.6,
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  // Large text shrinks to fit, because it is large already.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      tagline.replaceAll(' • ', '\n'),
                      semanticsLabel: tagline,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A line of text behind a coloured icon. The words up to a colon are bold.
class IconLine extends StatelessWidget {
  const IconLine(this.icon, this.text, {required this.color, super.key});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colon = text.indexOf(':') + 1;
    return Row(
      spacing: 12,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, color: color, size: 20),
          ),
        ),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: text.substring(0, colon),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: text.substring(colon)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
