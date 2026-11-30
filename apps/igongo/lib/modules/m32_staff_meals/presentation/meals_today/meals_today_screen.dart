// S32-04 Meals today, live: how many had each staff meal today, then who was
// served, with the time and how the card was read. Signed out, the design shows.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/catalog/catalog.dart';
import '../../../../shared/live/live_view.dart';
import '../../../../shared/screens/parts/purpose_text.dart';
import '../../../../shared/screens/parts/screen_list_view.dart';
import '../../../../shared/screens/screen_layout.dart';
import '../../../../shared/ui/list_row/igongo_list_row.dart';
import '../../application/meal_providers.dart';
import '../../domain/meal_rule.dart';
import '../../domain/served_day.dart';
import '../../domain/served_meal_claim.dart';

/// Meals today: counts per meal, then the served list.
class MealsTodayScreen extends ConsumerWidget {
  /// Creates the screen for [screen].
  const MealsTodayScreen(this.screen, {super.key});

  /// The screen's context.
  final ScreenContext screen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Step 1: the served list for today, in my scope.
    final served = ref.watch(servedTodayProvider);
    // Step 2: the meal names and hours, to label each count.
    final rules = ref.watch(mealRulesProvider).valueOrNull ?? const <MealRule>[];
    return LiveView<ServedDay>(
      screenName: screen.spec.name,
      value: served,
      onRetry: () {
        ref.invalidate(servedTodayProvider);
        ref.invalidate(mealRulesProvider);
      },
      sample: (_) => screenLayout(screen),
      builder: (context, day, _) => ScreenListView(
        children: [
          PurposeText(screen.spec.purpose),
          // Step 3: one count row per meal in the list; an empty list means every meal is off.
          if (rules.isEmpty) const IgongoListRow(title: 'No staff meals set up'),
          for (final r in rules)
            IgongoListRow(
              title: r.name,
              subtitle: '${r.startsAt} to ${r.endsAt}',
              status: '${day.counts[r.key] ?? 0} served',
              leading: const Icon(Icons.restaurant_outlined),
            ),
          // Step 4: who was served, newest first; nothing served yet shows a plain line.
          if (day.items.isEmpty) const IgongoListRow(title: 'Nobody has been served yet today'),
          for (final c in day.items)
            IgongoListRow(
              title: c.staffName,
              subtitle: '${_mealName(rules, c.mealKey)} · ${_timeOf(c)} · ${_methodWords(c.method)}',
              leading: const Icon(Icons.check_circle_outline),
            ),
        ],
      ),
    );
  }

  /// The meal's name for people, or its key when the meal is no longer on the list.
  String _mealName(List<MealRule> rules, String key) {
    for (final r in rules) {
      if (r.key == key) return r.name;
    }
    return key;
  }

  /// The local time of a served meal, as HH:MM.
  String _timeOf(ServedMealClaim c) =>
      '${c.at.hour.toString().padLeft(2, '0')}:${c.at.minute.toString().padLeft(2, '0')}';

  /// How the card was read, in words for people.
  String _methodWords(String method) => switch (method) {
    'nfc' => 'card tap',
    'qr' => 'QR scan',
    _ => 'picked by hand',
  };
}
