import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Pictures made by `art/render_art.py`.
enum Artwork {
  home,
  notation,
  lessons,
  topics,
  woodpecker,
  ahead,
  champions,
  play,
  review,
  progress,
  badge;

  String get asset => 'assets/images/$name.webp';
}

/// A wide picture at the top of a screen, with a few large [words] on it.
/// Every ` • ` in them starts a new line.
class PictureBanner extends StatelessWidget {
  const PictureBanner(this.artwork, this.words, {super.key});

  final Artwork artwork;
  final String words;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                      artwork.asset,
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
                      words.replaceAll(' • ', '\n'),
                      semanticsLabel: words.replaceAll(' •', ''),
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

/// A square picture that fades into the background.
class Vignette extends StatelessWidget {
  const Vignette(this.artwork, {super.key});

  final Artwork artwork;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: const RadialGradient(
      colors: [Colors.white, Colors.white, Colors.transparent],
      stops: [0, 0.6, 1],
    ).createShader,
    child: Image.asset(artwork.asset, excludeFromSemantics: true),
  );
}

/// A shield with a symbol on it; grey until it is [earned].
class ShieldBadge extends StatelessWidget {
  const ShieldBadge(this.icon, {required this.earned, super.key});

  final IconData icon;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final shield = SizedBox.square(
      dimension: 56,
      child: Stack(
        alignment: const Alignment(0, -0.1),
        children: [
          Image.asset(Artwork.badge.asset, excludeFromSemantics: true),
          Icon(icon, size: 24, color: Colors.white),
        ],
      ),
    );
    if (earned) return shield;
    return Opacity(
      opacity: 0.45,
      child: ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          0.3, 0.6, 0.1, 0, 0, //
          0.3, 0.6, 0.1, 0, 0, //
          0.3, 0.6, 0.1, 0, 0, //
          0, 0, 0, 1, 0, //
        ]),
        child: shield,
      ),
    );
  }
}

class RoundIcon extends StatelessWidget {
  const RoundIcon(this.icon, {required this.color, super.key});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color.withValues(alpha: 0.16),
    ),
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Icon(icon, color: color, size: 20),
    ),
  );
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
        RoundIcon(icon, color: color),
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
