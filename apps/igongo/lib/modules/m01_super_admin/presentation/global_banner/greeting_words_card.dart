// The home greeting words: the super admin types the morning, afternoon and evening
// greetings and the signed-out welcome line. Empty fields keep the app's built-in words.
// Saves the whole content document, so the banners and every other list are kept.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/api/api_client.dart';
import '../../../../shared/content/application/content_providers.dart';
import '../../../../shared/ui/button/igongo_button.dart';
import '../../../../shared/ui/card/igongo_card.dart';
import '../../../../shared/ui/field/igongo_field.dart';
import '../../../../shared/ui/toast/igongo_toast.dart';

/// The card with the four greeting fields and its save button.
class GreetingWordsCard extends ConsumerStatefulWidget {
  /// Creates the card for the whole [document] (saved back with the new words).
  const GreetingWordsCard({super.key, required this.document});

  /// The content document as the API returned it.
  final Json document;

  @override
  ConsumerState<GreetingWordsCard> createState() => _GreetingWordsCardState();
}

class _GreetingWordsCardState extends ConsumerState<GreetingWordsCard> {
  // One controller per word, filled from the saved document.
  late final Map<String, TextEditingController> _fields = {
    for (final key in _keys) key: TextEditingController(text: _saved[key] as String? ?? ''),
  };

  /// The four word keys, in the order the form shows them.
  static const _keys = ['greetingMorning', 'greetingAfternoon', 'greetingEvening', 'welcomeLine'];

  /// The saved words (the `texts` part of the document).
  Map<String, dynamic> get _saved => (widget.document['texts'] as Map<String, dynamic>?) ?? const {};

  @override
  void dispose() {
    // Step 1: free the four controllers when the card goes away.
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// Saves the typed words: trimmed, and empty stays empty (the app then uses its built-in words).
  Future<void> _save() async {
    // Step 1: trim each word and keep it under its key.
    final texts = {for (final key in _keys) key: _fields[key]!.text.trim()};
    try {
      // Step 2: save the whole document with the new words; every other list is kept.
      await ref.read(contentApiProvider).saveDocument({...widget.document, 'texts': texts});
      ref.invalidate(adminContentProvider);
      ref.invalidate(guestContentProvider);
      if (mounted) showIgongoToast(context, 'Greeting words saved.');
    } on Object {
      // Step 3: nothing was saved on the server; say so.
      if (mounted) showIgongoToast(context, 'Could not save the greeting words. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) => IgongoCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Step 4: one field per word; a hint shows what the empty field does.
        IgongoField(label: 'Morning greeting', hint: 'Good morning', controller: _fields['greetingMorning']),
        IgongoField(label: 'Afternoon greeting', hint: 'Good afternoon', controller: _fields['greetingAfternoon']),
        IgongoField(label: 'Evening greeting', hint: 'Good evening', controller: _fields['greetingEvening']),
        IgongoField(label: 'Welcome line (signed out)', hint: 'Welcome to Igongo', controller: _fields['welcomeLine']),
        const SizedBox(height: IgongoSpace.sm),
        IgongoButton(label: 'Save words', expand: true, onPressed: _save),
      ],
    ),
  );
}
