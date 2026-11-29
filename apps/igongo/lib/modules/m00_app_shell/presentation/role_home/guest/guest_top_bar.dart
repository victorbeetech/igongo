// The top row of the guest home: the greeting (time of day and first name), the place,
// then the Wi-Fi and bell round buttons. The Wi-Fi button shows only when the super admin has
// set a network. The WhatsApp button floats at the bottom (see the app shell).
// Colours and text sizes come from the theme tokens only.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/clock/app_clock.dart';
import '../../../../../shared/content/application/content_providers.dart';
import '../../../../../shared/format/greeting.dart';
import '../../../../../shared/content/domain/guest_texts.dart';
import '../../../../../shared/hotel/application/public_settings_providers.dart';
import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/icons/round_icon_button.dart';
import '../../../../m10_notifications/presentation/inbox/inbox_bell_button.dart';
import 'guest_wifi_dialog.dart';

/// The guest home's top row. [name] is the signed-in guest's, or null when signed out.
class GuestTopBar extends ConsumerWidget {
  /// Creates the top row; [onBell] opens the notification inbox.
  const GuestTopBar({super.key, this.name, required this.onBell});

  /// The guest's name, shown after the greeting.
  final String? name;

  /// Called when the bell is tapped.
  final VoidCallback onBell;

  /// Where the hotel is, shown under the greeting.
  static const hotelPlace = 'Mbarara, Uganda';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    // Step 1: the time now, from the app clock (pinned in tests).
    final now = ref.watch(clockProvider)();
    // Step 1b: the greeting words from the super admin; built-in words until they load.
    final texts = ref.watch(guestContentProvider).value?.texts ?? const GuestTexts();
    // Step 1c: the hotel's Wi-Fi from the super admin's settings; no icon while loading, on error, or when none is set.
    final hotel = ref.watch(publicSettingsProvider).valueOrNull?.hotel;
    final showWifi = hotel?.hasWifi ?? false;
    final wifiNetwork = hotel?.wifiNetwork.trim() ?? '';
    final wifiPassword = hotel?.wifiPassword ?? '';
    return Row(
      children: [
        // Step 2: the greeting on one line (cut with an ellipsis if long), then the place.
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greetingFor(now, name, texts: texts),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleLarge?.copyWith(color: p.primary, fontWeight: FontWeight.w700),
              ),
              Row(
                children: [
                  Icon(Icons.location_on, size: IgongoSpace.md, color: p.primaryText),
                  const SizedBox(width: IgongoSpace.xxs),
                  Text(hotelPlace, style: context.text.labelSmall?.copyWith(color: p.textMuted)),
                ],
              ),
            ],
          ),
        ),
        // Step 3: the Wi-Fi button (only when a network is set) and the bell, on the right, the same round style.
        // The gap sits inside the Wi-Fi step, so no empty space is left when the button is hidden.
        if (showWifi) ...[
          RoundIconButton(
            icon: Icons.wifi,
            tooltip: 'Guest Wi-Fi',
            // Step 3a: tapping opens the network name and password the super admin saved.
            onPressed: () => showGuestWifiDialog(context, network: wifiNetwork, password: wifiPassword),
          ),
          const SizedBox(width: IgongoSpace.sm),
        ],
        InboxBellButton(onPressed: onBell),
      ],
    );
  }
}
