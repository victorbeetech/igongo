// The card shown when the guest has no stay: "No stay yet? Make a reservation on
// WhatsApp." A tap opens the chat with the company number (the same helper every
// WhatsApp button uses).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../contact/open_whatsapp_chat.dart';
import '../../../contact/whatsapp_number_provider.dart';
import '../../../theme/theme.dart';
import '../../../ui/whatsapp/whatsapp_icon.dart';

/// The no-reservation card with its WhatsApp call to action.
class BookOnWhatsappCard extends ConsumerWidget {
  /// Creates the card.
  const BookOnWhatsappCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Step 1: no number set yet means no card (it would have nothing to open).
    if (ref.watch(hotelWhatsappDigitsProvider).isEmpty) return const SizedBox.shrink();
    final p = context.palette;
    final radius = BorderRadius.circular(IgongoRadius.md);
    return Material(
      color: p.surface,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        // Step 1: the whole card opens the WhatsApp chat.
        onTap: () => openWhatsappChat(context, ref),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: p.border),
          ),
          padding: const EdgeInsets.all(IgongoSpace.md),
          child: Row(
            spacing: IgongoSpace.sm,
            children: [
              // Step 2: the WhatsApp icon in a soft round badge.
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: p.success.withValues(alpha: 0.15), shape: BoxShape.circle),
                alignment: Alignment.center,
                child: const WhatsappIcon(size: 20),
              ),
              // Step 3: the words, the second part in bold red; they wrap rather than cut off.
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: 'No stay yet? ',
                    children: [
                      TextSpan(
                        text: 'Make a reservation on WhatsApp.',
                        style: TextStyle(color: p.primaryText, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  style: context.text.bodyMedium?.copyWith(color: p.text),
                ),
              ),
              Icon(Icons.chevron_right, color: p.primaryText),
            ],
          ),
        ),
      ),
    );
  }
}
