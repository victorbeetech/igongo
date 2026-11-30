// The staff home header from the Everyone base portal design: the Igongo mark on
// a red circle, the title "Staff Home", the hotel and the person's own ID, then
// the hotel's Wi-Fi button (only when the super admin set one) and the bell.
// Every value comes from the signed-in session or the super admin's settings.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../modules/m10_notifications/presentation/inbox/inbox_bell_button.dart';
import '../../../../../shared/hotel/application/public_settings_providers.dart';
import '../../../../../shared/session/session.dart';
import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/icons/round_icon_button.dart';
import '../../../../../shared/ui/logo/igongo_logo.dart';
import '../guest/guest_wifi_dialog.dart';

/// The header row at the top of a staff home.
class StaffHomeHeader extends ConsumerWidget {
  /// Creates the header for the signed-in [session]. [onBell] opens the person's notices.
  const StaffHomeHeader({super.key, required this.session, required this.onBell});

  /// The person's session: their ID is shown under the title.
  final Session session;

  /// Called when the bell is tapped.
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    // Step 1: the hotel's Wi-Fi from the super admin's settings; no button while loading, on error, or when none is set.
    final hotel = ref.watch(publicSettingsProvider).valueOrNull?.hotel;
    final showWifi = hotel?.hasWifi ?? false;
    final wifiNetwork = hotel?.wifiNetwork.trim() ?? '';
    final wifiPassword = hotel?.wifiPassword ?? '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.md, IgongoSpace.lg, IgongoSpace.sm),
      child: Row(
        spacing: IgongoSpace.md,
        children: [
          // Step 2: the mark on a red circle, as the design shows.
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: p.primary, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: const IgongoLogo(height: 26, onRed: true),
          ),
          // Step 3: the title, the hotel and the person's ID.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Staff Home', style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                Text(
                  'Igongo Biharwe • ID: ${session.displayId}',
                  style: context.text.bodySmall?.copyWith(color: p.textMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Step 4: the Wi-Fi button (only when set), then the bell, in the same round style as the guest home.
          if (showWifi)
            RoundIconButton(
              icon: Icons.wifi,
              tooltip: 'Wi-Fi',
              onPressed: () => showGuestWifiDialog(context, network: wifiNetwork, password: wifiPassword),
            ),
          InboxBellButton(onPressed: onBell),
        ],
      ),
    );
  }
}
