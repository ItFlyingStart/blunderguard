import 'package:material_ui/material_ui.dart';

import '../../app/artwork.dart';

/// A heading with a symbol, and one card with the rows below it.
class CategoryGroup extends StatelessWidget {
  const CategoryGroup({
    required this.symbol,
    required this.title,
    required this.children,
    super.key,
  });

  final (IconData, Color) symbol;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = symbol;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Row(
            spacing: 12,
            children: [
              RoundIcon(icon, color: color),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
            ],
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}
