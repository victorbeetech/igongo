// The Resort Experiences section: the heading and its line, then the super admin's
// cards in two columns. It shows a spinner while loading, a short message on error,
// and a friendly empty card when the hotel has added no cards yet.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
import '../../domain/resort_experience.dart';
import 'experience_tile.dart';

/// The Resort Experiences section for the list [experiences] (loading, error or data).
class ResortExperiencesGrid extends StatelessWidget {
  /// Creates the section; [onOpen] runs when a card is pressed (null leaves the cards still).
  const ResortExperiencesGrid({super.key, required this.experiences, this.onOpen});

  /// The cards, as loaded from the API.
  final AsyncValue<List<ResortExperience>> experiences;

  /// Called when any card is pressed (every card opens the same services list).
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: IgongoSpace.sm,
      children: [
        // Step 1: the heading and its line.
        Text(
          'Resort Experiences',
          style: context.text.headlineSmall?.copyWith(color: p.primaryText, fontWeight: FontWeight.w700),
        ),
        Text(
          'Handcrafted cultural & bespoke leisure services',
          style: context.text.bodySmall?.copyWith(color: p.textMuted),
        ),
        // Step 2: the cards, or the loading, error or empty state.
        experiences.when(
          loading: () => const Center(
            child: Padding(padding: EdgeInsets.all(IgongoSpace.lg), child: CircularProgressIndicator()),
          ),
          error: (_, _) => const _Message(text: 'Could not load the resort experiences. Pull down to try again.'),
          data: (items) => items.isEmpty
              ? const _Message(text: 'Resort experiences will appear here once the hotel adds them.')
              : _Grid(items: items, onOpen: onOpen),
        ),
      ],
    );
  }
}

/// The two-column layout of cards, in rows. Each row is as tall as its tallest card, so text
/// that wraps on a narrow phone never overflows, and the cards keep the super admin's order.
class _Grid extends StatelessWidget {
  /// Creates the grid.
  const _Grid({required this.items, this.onOpen});

  /// Called when a card is pressed.
  final VoidCallback? onOpen;

  /// The cards in order.
  final List<ResortExperience> items;

  @override
  Widget build(BuildContext context) {
    // Step 1: group the cards in pairs; a single last card leaves an empty half.
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      final second = i + 1 < items.length
          ? ExperienceTile(experience: items[i + 1], onTap: onOpen)
          : const SizedBox.shrink();
      // Step 2: one row: two equal columns with the gap between them, each as tall as the row needs.
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: IgongoSpace.md,
            children: [
              Expanded(
                child: ExperienceTile(experience: items[i], onTap: onOpen),
              ),
              Expanded(child: second),
            ],
          ),
        ),
      );
    }
    // Step 3: stack the rows with the same gap as between the columns.
    return Column(spacing: IgongoSpace.md, children: rows);
  }
}

/// A short message in a soft card, for the empty and error states.
class _Message extends StatelessWidget {
  /// Creates the message.
  const _Message({required this.text});

  /// The words to show.
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(IgongoSpace.lg),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(IgongoRadius.lg),
        border: Border.all(color: p.border),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: context.text.bodyMedium?.copyWith(color: p.textMuted),
      ),
    );
  }
}
