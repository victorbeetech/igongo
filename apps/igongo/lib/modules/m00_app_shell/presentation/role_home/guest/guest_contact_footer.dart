// The contact footer at the foot of the guest home: the hotel's address, the front desk
// hours, and a button that calls the front desk. The numbers and address come from the
// one shared contact file.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/contact/contact_launchers.dart';
import '../../../../../shared/hotel/application/public_settings_providers.dart';
import '../../../../../shared/theme/theme.dart';

/// The footer card with the address, the hours and the Call Front Desk button.
class GuestContactFooter extends ConsumerWidget {
  /// Creates the footer.
  const GuestContactFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    // Step 0: the hotel's details from the super admin's settings; empty values hide their line.
    final hotel = ref.watch(publicSettingsProvider).valueOrNull?.hotel;
    final address = hotel?.address.trim() ?? '';
    final phone = hotel?.phone.trim() ?? '';
    final hours = hotel?.hours.trim() ?? '';
    // Step 1: a soft card with the address and the hours, centred as the design shows.
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(IgongoSpace.md),
      decoration: BoxDecoration(color: p.surfaceAlt, borderRadius: BorderRadius.circular(IgongoRadius.lg)),
      child: Column(
        children: [
          if (address.isNotEmpty)
            Text(
              address,
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(color: p.textMuted),
            ),
          if (hours.isNotEmpty)
            Text(
              hours,
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(color: p.textMuted),
            ),
          // Step 2: the call button, only when the super admin has set a front desk number.
          if (phone.isNotEmpty)
            TextButton.icon(
              onPressed: () => callNumber(context, phone),
              icon: Icon(Icons.call_outlined, size: IgongoSpace.md, color: p.primary),
              label: Text(
                'Call Front Desk',
                style: context.text.labelMedium?.copyWith(color: p.primary, fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }
}
