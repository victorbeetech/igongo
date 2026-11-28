// The heading over one section of the Food tab's menu, such as "Grills & Barbecue".
// It can show a short line under the heading, and a trailing note on the right
// (such as the number of dishes on today).

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/theme.dart';

/// A title, an optional line under it, and an optional note on the right.
class FoodSectionTitle extends StatelessWidget {
  /// Creates the title block. [subtitle] and [trailing] are left out when null.
  const FoodSectionTitle({super.key, required this.title, this.subtitle, this.trailing});

  /// The heading.
  final String title;

  /// The short line under the heading, if any.
  final String? subtitle;

  /// A short note on the right of the heading row, such as "3 items", if any.
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    // Step 1: the heading row, with the trailing note taking only the width it needs.
    return Padding(
      padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.xl, IgongoSpace.lg, IgongoSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700, color: p.text),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: IgongoSpace.sm),
                Text(trailing!, style: text.bodySmall?.copyWith(color: p.textMuted)),
              ],
            ],
          ),
          // Step 2: the line under the heading, only when there is one.
          if (subtitle != null) ...[
            const SizedBox(height: IgongoSpace.xxs),
            Text(subtitle!, style: text.bodySmall?.copyWith(color: p.textMuted)),
          ],
        ],
      ),
    );
  }
}
