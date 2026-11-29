// The dialog to add or edit one banner. It returns the banner as JSON when saved,
// or null when cancelled. Fields left empty save as empty (the app then shows none).

import 'package:material_ui/material_ui.dart';

import '../../../../shared/api/api_client.dart';
import '../../../../shared/ui/button/igongo_button.dart';
import '../../../../shared/ui/field/igongo_field.dart';

/// Edits one banner. [banner] is the banner to edit, or a new one.
class BannerEditDialog extends StatefulWidget {
  /// Creates the dialog for [banner].
  const BannerEditDialog({super.key, required this.banner});

  /// The banner being edited, as JSON (id, active, sortOrder and its fields).
  final Json banner;

  @override
  State<BannerEditDialog> createState() => _BannerEditDialogState();
}

class _BannerEditDialogState extends State<BannerEditDialog> {
  // One controller per text field, filled from the banner when the dialog opens.
  late final _title = TextEditingController(text: widget.banner['title'] as String? ?? '');
  late final _subtitle = TextEditingController(text: widget.banner['subtitle'] as String? ?? '');
  late final _imageUrl = TextEditingController(text: widget.banner['imageUrl'] as String? ?? '');
  late final _linkTarget = TextEditingController(text: widget.banner['linkTarget'] as String? ?? '');
  late bool _active = widget.banner['active'] as bool? ?? true;

  @override
  void dispose() {
    // Step 1: free the four controllers when the dialog closes.
    _title.dispose();
    _subtitle.dispose();
    _imageUrl.dispose();
    _linkTarget.dispose();
    super.dispose();
  }

  /// Returns the edited banner, with empty text saved as null.
  void _save() {
    // Step 1: empty optional text becomes null, so the server keeps no blank value.
    String? orNull(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    // Step 2: keep the id and order; replace the editable fields.
    Navigator.of(context).pop<Json>({
      ...widget.banner,
      'title': _title.text.trim(),
      'subtitle': orNull(_subtitle),
      'imageUrl': orNull(_imageUrl),
      'linkTarget': orNull(_linkTarget),
      'active': _active,
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.banner['title'] == '' || widget.banner['title'] == null ? 'New banner' : 'Edit banner'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IgongoField(label: 'Title', controller: _title),
          IgongoField(label: 'Subtitle', controller: _subtitle),
          IgongoField(label: 'Picture link (https)', controller: _imageUrl, keyboardType: TextInputType.url),
          IgongoField(label: 'Tap goes to (app route or https link)', controller: _linkTarget),
          // Step 3: the switch shows the banner in the guest app or hides it.
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Show in the guest app'),
            value: _active,
            onChanged: (v) => setState(() => _active = v),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
      IgongoButton(label: 'Save', onPressed: _save),
    ],
  );
}
