// S01-11 Global banner, live: the super admin adds, edits, deletes, reorders and
// switches the banners the guest app shows. Every change saves the whole content
// document through the API and is recorded in the audit trail by the server.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/api/api_client.dart';
import '../../../../shared/catalog/catalog.dart';
import '../../../../shared/content/application/content_providers.dart';
import '../../../../shared/content/domain/banner_list.dart';
import '../../../../shared/live/live_view.dart';
import '../../../../shared/screens/parts/screen_list_view.dart';
import '../../../../shared/screens/screen_layout.dart';
import '../../../../shared/ui/button/igongo_button.dart';
import '../../../../shared/ui/card/igongo_card.dart';
import '../../../../shared/ui/section/section_header.dart';
import '../../../../shared/ui/toast/igongo_toast.dart';
import 'banner_edit_dialog.dart';
import 'greeting_words_card.dart';

/// The Global banner screen: the list of banners and the controls to change them.
class GlobalBannerScreen extends ConsumerWidget {
  /// Creates the screen for [screen].
  const GlobalBannerScreen(this.screen, {super.key});

  /// The screen's context.
  final ScreenContext screen;

  @override
  Widget build(BuildContext context, WidgetRef ref) => LiveView<Json>(
    screenName: screen.spec.name,
    value: ref.watch(adminContentProvider),
    onRetry: () => ref.invalidate(adminContentProvider),
    sample: (_) => screenLayout(screen),
    // Step 1: the banners in the document, in their saved order.
    builder: (context, doc, _) => _BannerBody(document: doc),
  );
}

/// The banners list and its controls.
class _BannerBody extends ConsumerWidget {
  /// Creates the list for the whole [document].
  const _BannerBody({required this.document});

  /// The content document as the API returned it; saved back whole.
  final Json document;

  /// The banners as a list of JSON maps.
  List<Json> get _banners => [for (final b in (document['banners'] as List<dynamic>?) ?? const []) b as Json];

  /// Saves [banners] into the document and refreshes the admin and guest views.
  Future<void> _save(BuildContext context, WidgetRef ref, List<Json> banners) async {
    // Step 1: keep every other list of the document as it is; only banners change.
    try {
      await ref.read(contentApiProvider).saveDocument({...document, 'banners': banners});
      ref.invalidate(adminContentProvider);
      ref.invalidate(guestContentProvider);
    } on Object {
      // Step 2: say so plainly; nothing was changed on the server.
      if (context.mounted) showIgongoToast(context, 'Could not save the banners. Try again.');
    }
  }

  /// Opens the edit dialog for [banner] (or a new one) and saves the result.
  Future<void> _edit(BuildContext context, WidgetRef ref, Json banner) async {
    final edited = await showDialog<Json>(context: context, builder: (_) => BannerEditDialog(banner: banner));
    if (edited == null || !context.mounted) return;
    // Step 2: a new banner (no title yet) is added; a known one is replaced.
    await _save(context, ref, savedBanner(_banners, edited));
  }

  /// Asks, then deletes the banner with [id].
  Future<void> _delete(BuildContext context, WidgetRef ref, String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this banner?'),
        content: const Text('It will no longer show in the guest app.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(c).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true && context.mounted) await _save(context, ref, withoutBanner(_banners, id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final banners = _banners;
    return ScreenListView(
      children: [
        // Step 1: the home greeting words, above the banners.
        const SectionHeader('Home greeting words'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
          child: GreetingWordsCard(document: document),
        ),
        const SectionHeader('Banners'),
        // Step 2: no banner yet: say so, and offer to add the first one.
        if (banners.isEmpty)
          const Padding(
            padding: EdgeInsets.all(IgongoSpace.lg),
            child: Text('No banners yet. Add one to show it in the guest app.'),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
            child: IgongoCard(
              child: Column(
                children: [
                  // Step 3: one row per banner, with its switch and its controls.
                  for (var i = 0; i < banners.length; i++)
                    _BannerRow(
                      banner: banners[i],
                      isFirst: i == 0,
                      isLast: i == banners.length - 1,
                      onToggle: (active) => _save(context, ref, savedBanner(banners, {...banners[i], 'active': active})),
                      onUp: () => _save(context, ref, movedBanner(banners, i, i - 1)),
                      onDown: () => _save(context, ref, movedBanner(banners, i, i + 1)),
                      onEdit: () => _edit(context, ref, banners[i]),
                      onDelete: () => _delete(context, ref, '${banners[i]['id']}'),
                    ),
                ],
              ),
            ),
          ),
        // Step 4: add a banner; it goes to the end of the list.
        Padding(
          padding: const EdgeInsets.all(IgongoSpace.lg),
          child: IgongoButton(
            label: 'Add banner',
            icon: Icons.add,
            expand: true,
            onPressed: () => _edit(context, ref, newBanner(DateTime.now(), sortOrder: banners.length)),
          ),
        ),
      ],
    );
  }
}

/// One banner in the list: its title, its switch, and the move, edit and delete buttons.
class _BannerRow extends StatelessWidget {
  /// Creates the row.
  const _BannerRow({
    required this.banner,
    required this.isFirst,
    required this.isLast,
    required this.onToggle,
    required this.onUp,
    required this.onDown,
    required this.onEdit,
    required this.onDelete,
  });

  /// The banner as JSON.
  final Json banner;

  /// True for the first row (its move-up button is off).
  final bool isFirst;

  /// True for the last row (its move-down button is off).
  final bool isLast;

  /// Called with the new switch value.
  final ValueChanged<bool> onToggle;

  /// Moves the banner one place up.
  final VoidCallback onUp;

  /// Moves the banner one place down.
  final VoidCallback onDown;

  /// Opens the edit dialog.
  final VoidCallback onEdit;

  /// Asks to delete the banner.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final title = banner['title'] as String? ?? '';
    final subtitle = banner['subtitle'] as String?;
    return ListTile(
      title: Text(title.isEmpty ? '(no title)' : title),
      subtitle: subtitle == null ? null : Text(subtitle),
      // Step 1: the switch on the left of the controls.
      trailing: Wrap(
        spacing: 0,
        children: [
          Switch(value: banner['active'] as bool? ?? true, onChanged: onToggle),
          IconButton(tooltip: 'Move up', icon: const Icon(Icons.arrow_upward), onPressed: isFirst ? null : onUp),
          IconButton(tooltip: 'Move down', icon: const Icon(Icons.arrow_downward), onPressed: isLast ? null : onDown),
          IconButton(tooltip: 'Edit', icon: const Icon(Icons.edit_outlined), onPressed: onEdit),
          IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete_outline), onPressed: onDelete),
        ],
      ),
    );
  }
}
