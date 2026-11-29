// The round WhatsApp button that floats over the Bookings tab. A tap opens the
// chat with the company number, the same as the other WhatsApp buttons.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../contact/open_whatsapp_chat.dart';
import '../../../contact/whatsapp_number_provider.dart';
import '../../../theme/theme.dart';
import '../../../ui/whatsapp/whatsapp_icon.dart';

/// The floating chat button.
class FloatingConcierge extends ConsumerWidget {
  /// Creates the button.
  const FloatingConcierge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Step 1: no number set yet means no bubble.
    if (ref.watch(hotelWhatsappDigitsProvider).isEmpty) return const SizedBox.shrink();
    final p = context.palette;
    return Tooltip(
      message: 'Chat with Concierge',
      child: Material(
        color: p.surface,
        elevation: 4,
        shape: CircleBorder(side: BorderSide(color: p.border)),
        child: InkWell(
          customBorder: const CircleBorder(),
          // Step 1: a tap opens the WhatsApp chat.
          onTap: () => openWhatsappChat(context, ref),
          child: const SizedBox(width: 48, height: 48, child: Center(child: WhatsappIcon(size: 28))),
        ),
      ),
    );
  }
}
