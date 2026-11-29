// The contact footer at the foot of the guest home: the hotel's address, the front desk
// hours, and a button that calls the front desk. The numbers and address come from the
// one shared contact file.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/contact/contact_details.dart';
import '../../../../../shared/contact/contact_launchers.dart';
import '../../../../../shared/theme/theme.dart';

/// The footer card with the address, the hours and the Call Front Desk button.
class GuestContactFooter extends StatelessWidget {
  /// Creates the footer.
  const GuestContactFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // Step 1: a soft card with the address and the hours, centred as the design shows.
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(IgongoSpace.md),
      decoration: BoxDecoration(color: p.surfaceAlt, borderRadius: BorderRadius.circular(IgongoRadius.lg)),
      child: Column(
        children: [
          Text(
            ContactDetails.location,
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(color: p.textMuted),
          ),
          Text(
            'Front desk available 24/7',
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(color: p.textMuted),
          ),
          // Step 2: the call button, with the front desk number read out by the phone.
          TextButton.icon(
            onPressed: () => callNumber(context, ContactDetails.frontDeskDial),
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
