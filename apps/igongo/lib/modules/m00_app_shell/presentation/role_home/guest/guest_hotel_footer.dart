// The Home footer: the hotel's address and reception hours, with the front desk
// call and the guest Wi-Fi line. Each link appears only when the super admin has
// set its value, and the Wi-Fi line opens the network name and password.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/contact/contact_launchers.dart';
import '../../../../../shared/hotel/hotel_profile.dart';
import '../../../../../shared/hotel/hotel_profile_provider.dart';
import '../../../../../shared/theme/theme.dart';

/// The footer card at the foot of the guest Home.
class GuestHotelFooter extends ConsumerWidget {
  /// Creates the footer.
  const GuestHotelFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Step 1: while the profile loads, or if it cannot load, show nothing extra.
    final profile = ref.watch(hotelProfileProvider).valueOrNull ?? HotelProfile.empty;
    final p = context.palette;
    final hasPhone = profile.phone.trim().isNotEmpty;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(IgongoSpace.lg),
      decoration: BoxDecoration(
        color: p.warmCard,
        borderRadius: BorderRadius.circular(IgongoSpace.xl),
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: [
          // Step 2: the address, then the reception hours, centred as in the design.
          if (profile.address.trim().isNotEmpty)
            Text(
              profile.address,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(color: p.textMuted),
            ),
          Text(
            'Reception open 24/7',
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(color: p.textMuted),
          ),
          // Step 3: the links row. Each link appears only when it has a value.
          if (hasPhone || profile.hasWifi)
            Padding(
              padding: const EdgeInsets.only(top: IgongoSpace.sm),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: IgongoSpace.md,
                runSpacing: IgongoSpace.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (hasPhone)
                    _FooterLink(
                      icon: Icons.call_outlined,
                      label: 'Call Front Desk',
                      onTap: () => callNumber(context, profile.phone),
                    ),
                  if (hasPhone && profile.hasWifi) Text('•', style: context.text.bodySmall?.copyWith(color: p.textMuted)),
                  if (profile.hasWifi)
                    _FooterLink(
                      icon: Icons.wifi,
                      label: 'Guest High-Speed Wi-Fi',
                      onTap: () => _showWifi(context, profile),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One tappable footer link: a small icon and red text.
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(IgongoSpace.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: IgongoSpace.xxs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: IgongoSpace.md, color: p.primaryText),
            const SizedBox(width: IgongoSpace.xxs),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelMedium?.copyWith(color: p.primaryText, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows the Wi-Fi network name and password in a dialog. An empty password means an open network.
Future<void> _showWifi(BuildContext context, HotelProfile profile) {
  // Step 1: a dialog with the network and, when there is one, the password.
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Guest High-Speed Wi-Fi'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Network: ${profile.wifiNetwork}'),
          const SizedBox(height: IgongoSpace.xs),
          Text(profile.wifiPassword.isEmpty ? 'No password needed.' : 'Password: ${profile.wifiPassword}'),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Close')),
      ],
    ),
  );
}
