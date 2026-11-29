// The title row at the top of the Bookings tab: a calendar badge with the title
// "Bookings & Services", then the receipts and transaction history buttons.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
import 'header_round_button.dart';

/// The Bookings tab header.
class BookingsHomeHeader extends StatelessWidget {
  /// Creates the header; [onCalendar] opens the booking calendar, [onReceipts] the receipts, [onHistory] the transaction history.
  const BookingsHomeHeader({super.key, required this.onCalendar, required this.onReceipts, required this.onHistory});

  /// Opens the booking calendar (the calendar badge is a tap target).
  final VoidCallback onCalendar;

  /// Opens the receipts.
  final VoidCallback onReceipts;

  /// Opens the transaction history.
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.sm, IgongoSpace.sm, IgongoSpace.sm),
        child: Row(
          children: [
            // Step 1: the calendar badge (it opens the booking calendar), then the title (it may wrap on large text).
            Tooltip(
              message: 'Booking calendar',
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(IgongoRadius.md),
                  onTap: onCalendar,
                  // A 48 pixel tap area (the accessibility minimum) around the 36 pixel badge.
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: p.primaryContainer,
                          borderRadius: BorderRadius.circular(IgongoRadius.md),
                        ),
                        child: Icon(Icons.calendar_month_outlined, size: 20, color: p.primaryText),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: IgongoSpace.sm),
            Expanded(
              child: Text(
                'Bookings & Services',
                style: context.text.headlineSmall?.copyWith(color: p.primaryText, fontWeight: FontWeight.w700),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Step 2: the receipts button, then the transaction history button.
            HeaderRoundButton(icon: Icons.receipt_long_outlined, tooltip: 'Receipts', onPressed: onReceipts),
            HeaderRoundButton(icon: Icons.history, tooltip: 'Transaction History', onPressed: onHistory),
          ],
        ),
      ),
    );
  }
}
