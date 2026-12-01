// The "See more services" sheet: every resort experience in one list. A tap on a row
// closes the sheet and opens that screen.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/text/limited_text.dart';
import 'guest_experience.dart';

/// Opens the sheet listing [items]. [onOpen] receives the screen ID of the tapped row.
Future<void> showGuestServicesSheet(
  BuildContext context, {
  required List<GuestExperience> items,
  required ValueChanged<String> onOpen,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      final p = sheetContext.palette;
      // Step 1: with no tiles, say so in words; otherwise one row per experience.
      if (items.isEmpty) {
        return Padding(
          padding: const EdgeInsets.all(IgongoSpace.lg),
          child: Text(
            'No services are published yet.',
            style: sheetContext.text.bodyMedium?.copyWith(color: p.textMuted),
          ),
        );
      }
      return SafeArea(
        child: ListView.separated(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: IgongoSpace.sm),
          itemCount: items.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final item = items[i];
            return ListTile(
              leading: Icon(item.icon, color: p.primary),
              title: LimitedText(item.label, maxLines: 2, style: sheetContext.text.titleSmall),
              subtitle: LimitedText(item.subtitle, maxLines: 3, style: sheetContext.text.bodySmall?.copyWith(color: p.textMuted)),
              trailing: Icon(Icons.chevron_right, color: p.primary),
              onTap: () {
                // Step 2: close the sheet, then open the tapped screen.
                Navigator.of(sheetContext).pop();
                onOpen(item.screenId);
              },
            );
          },
        ),
      );
    },
  );
}
