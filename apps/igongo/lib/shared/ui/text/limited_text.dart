// A text block with a maximum number of lines. When the text is longer than
// that, it ends with an ellipsis and a "more" link; tapping the link expands
// the full text, and "less" collapses it again. Short text shows as-is.

import 'package:material_ui/material_ui.dart';

/// Text limited to [maxLines] lines, with an expandable "more" link when cut.
class LimitedText extends StatefulWidget {
  /// Creates the text. [maxLines] is the most lines shown before the "more" link.
  const LimitedText(this.text, {super.key, required this.maxLines, this.style, this.linkStyle});

  /// The full text.
  final String text;

  /// The most lines shown while collapsed.
  final int maxLines;

  /// The text style for the body.
  final TextStyle? style;

  /// The style for the "more" and "less" link.
  final TextStyle? linkStyle;

  @override
  State<LimitedText> createState() => _LimitedTextState();
}

class _LimitedTextState extends State<LimitedText> {
  /// Whether the full text is showing.
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final linkStyle = widget.linkStyle ??
        (widget.style ?? DefaultTextStyle.of(context).style).copyWith(fontWeight: FontWeight.w600);
    return LayoutBuilder(
      builder: (context, constraints) {
        // Step 1: measure whether the text fits in the allowed lines at this width.
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: widget.style ?? DefaultTextStyle.of(context).style),
          maxLines: widget.maxLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;

        // Step 2: short text, or text the guest has expanded, shows in full with a "less" link when expanded.
        if (!overflows) {
          return Text(widget.text, style: widget.style);
        }
        if (_expanded) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.text, style: widget.style),
              _Link(label: 'less', style: linkStyle, onTap: () => setState(() => _expanded = false)),
            ],
          );
        }
        // Step 3: collapsed and too long: the cut text with an ellipsis, then the "more" link.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.text, style: widget.style, maxLines: widget.maxLines, overflow: TextOverflow.ellipsis),
            _Link(label: 'more', style: linkStyle, onTap: () => setState(() => _expanded = true)),
          ],
        );
      },
    );
  }
}

/// A small tappable text link used for "more" and "less".
class _Link extends StatelessWidget {
  /// Creates the link.
  const _Link({required this.label, required this.style, required this.onTap});

  /// The visible word, such as "more".
  final String label;

  /// The link text style.
  final TextStyle style;

  /// Called when the link is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(label, style: style),
      ),
    );
  }
}
