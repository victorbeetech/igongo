// The row of pill tabs under the banner: Active Stays (with its count), E-Receipts
// (with its count), Past Visits and Saved. The selected pill is filled red. Each
// pill opens its screen; Saved has no screen yet, so it says so.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';

/// The pill tabs. [activeCount] and [invoiceCount] are null while loading or on error (no count shown).
class BookingSegmentTabs extends StatelessWidget {
  /// Creates the row; [open] receives a screen number to open.
  const BookingSegmentTabs({super.key, required this.activeCount, required this.invoiceCount, required this.open});

  /// Upcoming stays, or null while unknown.
  final int? activeCount;

  /// Invoices (E-Receipts), or null while unknown.
  final int? invoiceCount;

  /// Opens a screen by its number.
  final void Function(String screenId) open;

  /// The My bookings screen (Active Stays and Past Visits).
  static const _myBookingsId = 'S67-06';

  /// The receipts screen (E-Receipts).
  static const _receiptsId = 'S78-06';

  @override
  Widget build(BuildContext context) {
    // Step 1: a row that scrolls sideways on a small phone rather than squeezing the pills.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg, vertical: IgongoSpace.xs),
      child: Row(
        spacing: IgongoSpace.sm,
        children: [
          _Pill(
            label: _withCount('Active Stays', activeCount),
            icon: Icons.check,
            selected: true,
            onTap: () => open(_myBookingsId),
          ),
          _Pill(
            label: _withCount('E-Receipts', invoiceCount),
            icon: Icons.receipt_long_outlined,
            onTap: () => open(_receiptsId),
          ),
          _Pill(label: 'Past Visits', icon: Icons.history, onTap: () => open(_myBookingsId)),
          _Pill(
            label: 'Saved',
            icon: Icons.bookmark_outline,
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Saved items are not available yet.')),
            ),
          ),
        ],
      ),
    );
  }

  /// The words with the count in brackets, such as `E-Receipts (3)`; just the words while the count is unknown.
  static String _withCount(String words, int? count) => count == null ? words : '$words ($count)';
}

/// One pill: an icon and words in a rounded shape, filled red when selected.
class _Pill extends StatelessWidget {
  /// Creates the pill.
  const _Pill({required this.label, required this.icon, required this.onTap, this.selected = false});

  /// The words on the pill.
  final String label;

  /// The icon before the words (a check on the selected pill).
  final IconData icon;

  /// What the tap does.
  final VoidCallback onTap;

  /// True for the filled red pill.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final ink = selected ? p.onPrimary : p.text;
    return Material(
      color: selected ? p.primary : p.surface,
      shape: StadiumBorder(side: BorderSide(color: selected ? p.primary : p.border)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        // Step 1: the pill's padding keeps a tall enough tap area.
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.md, vertical: IgongoSpace.sm),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: IgongoSpace.xs,
            children: [
              Icon(icon, size: 14, color: selected ? p.onPrimary : p.textMuted),
              Text(
                label,
                style: context.text.labelLarge?.copyWith(
                  color: ink,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
                maxLines: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
