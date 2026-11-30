// One result card in the scan screen's recent list: the tap's words, a
// colour for how it turned out, and the actions a card can need (assigning
// an unassigned chip, or moving a card someone already holds).

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../ui/button/igongo_button.dart';
import '../ui/card/igongo_card.dart';
import 'assign_card_sheet.dart';
import 'scan_outcome.dart';

/// One outcome, shown as a card with its actions.
class ScanResultCard extends StatelessWidget {
  /// Creates the card for [outcome].
  const ScanResultCard({super.key, required this.outcome, required this.showAssign});

  /// What happened on the tap.
  final ScanOutcome outcome;

  /// True in the lookup mode, where a held card can be moved to someone else.
  final bool showAssign;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // Step 1: the colour says how it went (done, already, error, needs a card).
    final tone = switch (outcome.tone) {
      OutcomeTone.done => p.success,
      OutcomeTone.already => p.warning,
      OutcomeTone.error => p.error,
      OutcomeTone.needsCard => p.info,
    };
    // Step 2: an unassigned card, or a held card in the lookup mode, can be assigned.
    final canAssign = outcome.tone == OutcomeTone.needsCard || (showAssign && outcome.tap.holderStaffId != null);
    return IgongoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: IgongoSpace.xs,
        children: [
          Row(
            children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: tone, shape: BoxShape.circle)),
              const SizedBox(width: IgongoSpace.sm),
              Expanded(child: Text(outcome.title, style: context.text.titleMedium)),
              Text(_timeText(outcome.at), style: TextStyle(color: p.textMuted)),
            ],
          ),
          Text(outcome.detail, style: TextStyle(color: p.textMuted)),
          if (canAssign)
            IgongoButton(
              label: outcome.tap.holderStaffId == null ? 'Assign to a person' : 'Move to someone else',
              variant: ButtonVariant.secondary,
              expand: true,
              onPressed: () => showAssignCardSheet(context, outcome.tap),
            ),
        ],
      ),
    );
  }

  /// "08:05" from the phone's clock.
  String _timeText(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}
