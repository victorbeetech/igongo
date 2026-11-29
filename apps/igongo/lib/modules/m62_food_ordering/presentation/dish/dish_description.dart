// The dish description, cut to three lines. When the text runs longer, a
// "...more" link opens the full text, and "less" folds it back. The cut is
// measured on the real text, so a short description shows no link.

import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/theme.dart';

/// The most lines the description shows before the "more" link.
const int kDescriptionLines = 3;

/// The description text, three lines at most, with an expand link when it is longer.
class DishDescription extends StatefulWidget {
  /// Creates the description for [text].
  const DishDescription({super.key, required this.text});

  /// The restaurant's description of the dish.
  final String text;

  @override
  State<DishDescription> createState() => _DishDescriptionState();
}

class _DishDescriptionState extends State<DishDescription> {
  /// True once the guest has opened the full text.
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = context.text.bodyMedium?.copyWith(color: palette.textMuted);
    return LayoutBuilder(
      builder: (context, constraints) {
        // Step 1: measure the full text at this width, to know whether it runs past three lines.
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: kDescriptionLines,
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        // Step 2: the text itself, cut to three lines until the guest opens it.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.text,
              style: style,
              maxLines: _expanded ? null : kDescriptionLines,
              overflow: _expanded ? TextOverflow.clip : TextOverflow.ellipsis,
            ),
            // Step 3: the link, only when the text was cut.
            if (overflows)
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 0)),
                onPressed: () => setState(() => _expanded = !_expanded),
                child: Text(
                  _expanded ? 'less' : '...more',
                  style: context.text.labelLarge?.copyWith(color: palette.primaryText),
                ),
              ),
          ],
        );
      },
    );
  }
}
