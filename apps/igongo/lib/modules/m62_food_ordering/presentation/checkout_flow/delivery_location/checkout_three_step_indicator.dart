// The three-step checkout indicator from the design: Location, Payment and
// Review, joined by a line. Finished steps show a tick, the current one is
// filled in the brand red, and the rest are outlined.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/theme/theme.dart';

/// Shows checkout progress across three named steps.
class CheckoutThreeStepIndicator extends StatelessWidget {
  /// Creates the indicator for [currentStep] (1 to 3).
  const CheckoutThreeStepIndicator({super.key, required this.currentStep, this.names = _defaultNames});

  /// The step the guest is on, from 1 to 3.
  final int currentStep;

  /// The three step names, in order. The review step words the last one "3. Place Order".
  final List<String> names;

  /// The names the delivery and payment steps show.
  static const List<String> _defaultNames = ['Location', 'Payment', 'Review'];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      label: 'Step $currentStep of 3',
      child: Row(
        children: [
          // Step 1: each step is a badge with its name under it, and a line
          // after every badge except the last.
          for (var i = 0; i < names.length; i++) ...[
            _StepBadge(number: i + 1, name: names[i], currentStep: currentStep),
            if (i < names.length - 1)
              Expanded(
                child: Padding(
                  // Step 2: the connecting line sits level with the badge centres.
                  padding: const EdgeInsets.only(bottom: IgongoSpace.lg),
                  child: Divider(
                    height: 2,
                    thickness: 2,
                    color: i + 1 < currentStep ? palette.success : palette.border,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// One step's badge: a tick when done, the number when current or not yet reached.
class _StepBadge extends StatelessWidget {
  /// Creates the badge for [number] with its [name].
  const _StepBadge({required this.number, required this.name, required this.currentStep});

  /// This step's number, from 1 to 3.
  final int number;

  /// The step's name, under the badge.
  final String name;

  /// The step the guest is on.
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final done = number < currentStep;
    final current = number == currentStep;
    // Step 3: pick the colours from the state of this step.
    final fill = done ? palette.success : (current ? palette.primary : palette.surface);
    final ink = done || current ? palette.onPrimary : palette.textMuted;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 15,
          backgroundColor: fill,
          child: done
              ? Icon(Icons.check, size: 18, color: ink)
              : Text(
                  '$number',
                  style: context.text.labelLarge?.copyWith(color: ink, fontWeight: FontWeight.w700),
                ),
        ),
        const SizedBox(height: IgongoSpace.xs),
        Text(
          name,
          style: context.text.labelSmall?.copyWith(
            color: current ? palette.primary : palette.textMuted,
            fontWeight: current ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
