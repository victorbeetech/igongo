// The NFC scan modes as rows on a staff home: one row per mode, each opening
// its scan screen. The server checks the person's permissions on every tap,
// so a role without a mode sees its refusal on the screen, not a hidden row.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../bookings/domain/booking_place.dart';
import '../bookings/presentation/ticket_verify_screen.dart';
import '../ui/list_row/igongo_list_row.dart';
import 'scan_mode.dart';
import 'scan_mode_screen.dart';

/// The room booking place, for the guest check-in row. Same path and module key as the rooms module.
const _roomPlace = BookingPlace(path: '/api/rooms', module: 'room-bookings', unit: 'room');

/// The mode rows, one per [ScanMode].
class ScanModeTiles extends StatelessWidget {
  /// Creates the rows.
  const ScanModeTiles({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final mode in ScanMode.values)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
          child: IgongoListRow(
            title: 'Scan for ${mode.label.toLowerCase()}',
            subtitle: mode.help,
            leading: Icon(mode.icon),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ScanModeScreen(mode: mode))),
          ),
        ),
      // Guest check-in: opens the ticket check screen. It reads a signed ticket QR and checks a guest in only when the verdict is Valid (the server enforces this).
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
        child: IgongoListRow(
          title: 'Guest check-in',
          subtitle: 'Scan a guest ticket. Check in only when it is valid.',
          leading: const Icon(Icons.how_to_reg_outlined),
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TicketVerifyScreen(place: _roomPlace))),
        ),
      ),
    ],
  );
}
