// The time-of-day greeting for the guest home, in the hotel's time zone
// (UTC+3, no daylight saving). The words come from the super admin's content
// (see shared/content); an empty word keeps the built-in one.

import '../content/domain/guest_texts.dart';

/// "Good morning", "Good afternoon" or "Good evening" for [now] (UTC), then
/// ", [name]" when a first name is known. [texts] overrides the three words.
String greetingFor(DateTime now, String? name, {GuestTexts texts = const GuestTexts()}) {
  // Step 1: the hotel's local hour.
  final hour = now.toUtc().add(const Duration(hours: 3)).hour;
  // Step 2: pick the period's word: the super admin's if set, else the built-in one.
  final word = hour < 12
      ? _or(texts.greetingMorning, 'Good morning')
      : (hour < 17 ? _or(texts.greetingAfternoon, 'Good afternoon') : _or(texts.greetingEvening, 'Good evening'));
  final first = name?.trim().split(' ').first ?? '';
  return first.isEmpty ? word : '$word, $first';
}

/// [custom] when it has text, else [builtIn].
String _or(String custom, String builtIn) => custom.trim().isEmpty ? builtIn : custom.trim();
