// The assistance strip under the offer slot: a WhatsApp icon, two lines of words and an
// arrow. A tap opens the WhatsApp chat with the hotel's concierge (the number the super
// admin sets on the server).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/contact/open_whatsapp_chat.dart';
import '../../../../../shared/contact/whatsapp_number_provider.dart';
import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/whatsapp/whatsapp_icon.dart';

/// The WhatsApp assistance strip. It is a card that opens the chat when tapped.
class GuestWhatsappStrip extends ConsumerWidget {
  /// Creates the strip.
  const GuestWhatsappStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Step 0: no number set yet means no strip.
    if (ref.watch(hotelWhatsappDigitsProvider).isEmpty) return const SizedBox.shrink();
    final p = context.palette;
    // Step 1: the whole strip is one tappable card.
    return Material(
      color: p.surfaceAlt,
      borderRadius: BorderRadius.circular(IgongoRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(IgongoRadius.lg),
        onTap: () => openWhatsappChat(context, ref),
        child: Padding(
          padding: const EdgeInsets.all(IgongoSpace.md),
          child: Row(
            children: [
              // Step 2: the WhatsApp badge on the left, in its soft green circle.
              Container(
                width: IgongoSpace.xxl,
                height: IgongoSpace.xxl,
                decoration: BoxDecoration(color: p.success.withValues(alpha: 0.18), shape: BoxShape.circle),
                child: const Center(child: WhatsappIcon(size: IgongoSpace.lg)),
              ),
              const SizedBox(width: IgongoSpace.sm),
              // Step 3: the two lines of words, cut with an ellipsis if they are too long.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Need assistance or custom reservations?',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelLarge?.copyWith(color: p.text, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'Chat with Igongo Front Desk on WhatsApp',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(color: p.textMuted),
                    ),
                  ],
                ),
              ),
              // Step 4: the arrow on the right says the strip goes somewhere.
              Icon(Icons.chevron_right, color: p.primary),
            ],
          ),
        ),
      ),
    );
  }
}
