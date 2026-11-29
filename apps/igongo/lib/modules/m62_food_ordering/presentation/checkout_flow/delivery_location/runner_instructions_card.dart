// The delivery instructions for the runner: a note box, quick-tap suggestion
// chips that fill the note, and the contact number the runner calls.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/theme/theme.dart';
import '../checkout_section_card.dart';

/// The runner instructions card. The chips add their text to the note.
class RunnerInstructionsCard extends StatelessWidget {
  /// Creates the card around the note [controller] and the runner's [contactNumber].
  const RunnerInstructionsCard({super.key, required this.controller, required this.contactNumber});

  /// The note the guest types for the runner.
  final TextEditingController controller;

  /// The number the runner rings, or null while it is not set on the server.
  final String? contactNumber;

  /// The quick suggestions, each added to the note when tapped.
  static const List<String> _suggestions = ['Patio table', 'Ring chime', 'Call on arrival'];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return CheckoutSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step 1: the heading and the word "Optional".
          Row(
            children: [
              Expanded(child: Text('Instructions for resort runner', style: context.text.titleSmall)),
              Text('Optional', style: context.text.labelSmall?.copyWith(color: palette.textMuted)),
            ],
          ),
          const SizedBox(height: IgongoSpace.md),
          // Step 2: the note box.
          TextField(
            controller: controller,
            maxLines: 3,
            minLines: 3,
            decoration: const InputDecoration(hintText: 'For example: ring the chalet chime twice, place the tray on the verandah table'),
          ),
          const SizedBox(height: IgongoSpace.sm),
          // Step 3: the suggestion chips, wrapping onto a new line when they do not fit.
          Wrap(
            spacing: IgongoSpace.sm,
            runSpacing: IgongoSpace.sm,
            children: [
              for (final s in _suggestions)
                ActionChip(
                  label: Text('+ $s'),
                  onPressed: () => _addSuggestion(controller, s),
                ),
            ],
          ),
          const SizedBox(height: IgongoSpace.md),
          // Step 4: the runner's contact line, or a note when it is not set.
          DecoratedBox(
            decoration: BoxDecoration(
              color: palette.background,
              borderRadius: BorderRadius.circular(IgongoRadius.md),
            ),
            child: Padding(
              padding: const EdgeInsets.all(IgongoSpace.md),
              child: Row(
                children: [
                  Icon(Icons.call_outlined, color: palette.textMuted),
                  const SizedBox(width: IgongoSpace.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Contact for runner', style: context.text.labelSmall?.copyWith(color: palette.textMuted)),
                        Text(
                          contactNumber ?? 'Not set yet',
                          style: context.text.titleSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Adds [suggestion] to the end of the note, on its own line when the note already has text.
  static void _addSuggestion(TextEditingController controller, String suggestion) {
    final current = controller.text.trimRight();
    controller.text = current.isEmpty ? suggestion : '$current\n$suggestion';
    // Step 1: keep the cursor at the end so the guest can keep typing.
    controller.selection = TextSelection.collapsed(offset: controller.text.length);
  }
}
