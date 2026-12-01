// The contact footer at the foot of the guest home: the hotel's address, the front desk
// hours, and a button that calls the front desk. The numbers and address come from the
// one shared contact file. The Wi-Fi details moved to the top bar (see guest_top_bar.dart).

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
      decoration: BoxDecoration(color: p.warmCard, borderRadius: BorderRadius.circular(IgongoRadius.lg)),
      child: Column(
        children: [
          // Step 1a: the address and the hours on one wrapped line, joined by a dot as the design shows.
          if (address.isNotEmpty || hours.isNotEmpty)
            Text(
              [address, hours].where((t) => t.isNotEmpty).join(' • '),
              textAlign: TextAlign.center,
              style: context.text.titleSmall?.copyWith(color: p.textMuted, fontWeight: FontWeight.w400),
            ),
          // Step 2: the Call Front Desk link, shown only when the super admin has set a phone number.
          if (phone.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: IgongoSpace.xs),
              child: _FooterLink(
                icon: Icons.call_outlined,
                label: 'Call Front Desk',
                onTap: () => callNumber(context, phone),
              ),
            ),
        ],
      ),
    );
  }
}

/// One tappable footer link: a small icon and primary-coloured text, with a compact tap area.
class _FooterLink extends StatelessWidget {
  /// Creates a link with its [icon], [label] and tap action.
  const _FooterLink({required this.icon, required this.label, required this.onTap});

  /// The icon before the label.
  final IconData icon;

  /// The link text.
  final String label;

  /// Runs when the link is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // Step 1: the icon and label in one row, with a small padded tap area.
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(IgongoRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.xs, vertical: IgongoSpace.xxs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: IgongoSpace.md, color: p.onPrimaryContainer),
            const SizedBox(width: IgongoSpace.xxs),
            Text(
              label,
              style: context.text.titleSmall?.copyWith(color: p.onPrimaryContainer, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
