// The "Did You Know?" heritage card on the guest home. It shows the first enabled story the
// super admin added (its title and its short line). The card is only drawn when a story exists.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/home_content/domain/home_story.dart';
import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/text/limited_text.dart';

/// The heritage card for [story].
class GuestDidYouKnow extends StatelessWidget {
  /// Creates the card for [story].
  const GuestDidYouKnow({super.key, required this.story});

  /// The story the card shows.
  final HomeStory story;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // Step 1: a soft card with the label on top, then the story's title and line.
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(IgongoSpace.lg),
      decoration: BoxDecoration(color: p.surfaceAlt, borderRadius: BorderRadius.circular(IgongoRadius.lg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step 2: the label row with the history icon.
          Row(
            children: [
              Container(
                width: IgongoSpace.xl,
                height: IgongoSpace.xl,
                decoration: BoxDecoration(color: p.primary.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: Icon(Icons.history_edu, size: IgongoSpace.md, color: p.primary),
              ),
              const SizedBox(width: IgongoSpace.sm),
              Text(
                'DID YOU KNOW?',
                style: context.text.labelSmall?.copyWith(color: p.secondary, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: IgongoSpace.sm),
          // Step 3: the story's title, then its line of words.
          LimitedText(
            story.title,
            maxLines: 2,
            style: context.text.titleMedium?.copyWith(color: p.primary, fontWeight: FontWeight.w700),
          ),
          if (story.subtitle.isNotEmpty) ...[
            const SizedBox(height: IgongoSpace.xxs),
            LimitedText(story.subtitle, maxLines: 3, style: context.text.bodyMedium?.copyWith(color: p.text)),
          ],
        ],
      ),
    );
  }
}
