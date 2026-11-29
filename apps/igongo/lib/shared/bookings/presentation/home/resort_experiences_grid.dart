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
  /// Creates the section.
  const ResortExperiencesGrid({super.key, required this.experiences});

  /// The cards, as loaded from the API.
  final AsyncValue<List<ResortExperience>> experiences;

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
              : _Grid(items: items),
        ),
      ],
    );
  }
}

/// The two-column grid of cards; the cards keep the super admin's order.
class _Grid extends StatelessWidget {
  /// Creates the grid.
  const _Grid({required this.items});

  /// The cards in order.
  final List<ResortExperience> items;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: IgongoSpace.md,
      mainAxisSpacing: IgongoSpace.md,
      // Step 1: each card is a little taller than wide, as on the design.
      childAspectRatio: 0.8,
      children: [for (final e in items) ExperienceTile(experience: e)],
    );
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
      child: Text(text, textAlign: TextAlign.center, style: context.text.bodyMedium?.copyWith(color: p.textMuted)),
    );
  }
}
