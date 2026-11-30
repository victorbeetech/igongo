// Assigning a card to a person, from a scan result. Three cases:
//   - an unregistered chip: it is registered as a new card, then given out;
//   - a blank card: it is given to the person found;
//   - a card that already has a holder: its holder is shown and a reassign
//     needs a second confirmation (the card goes back to stock, then to the new person).
// The search uses the HR staff search, so only real staff can be picked.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api_exception.dart';
import '../theme/theme.dart';
import '../ui/button/igongo_button.dart';
import '../ui/field/igongo_field.dart';
import '../ui/toast/igongo_toast.dart';
import 'nfc_api.dart';
import 'nfc_providers.dart';
import 'nfc_tap.dart';

/// Opens the assign sheet for [tap]. Returns true when a card was given out.
Future<bool?> showAssignCardSheet(BuildContext context, NfcTap tap) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  builder: (_) => AssignCardSheet(tap: tap),
);

/// The assign sheet body: who holds the card, a staff search, and the pick.
class AssignCardSheet extends ConsumerStatefulWidget {
  /// Creates the sheet for [tap].
  const AssignCardSheet({super.key, required this.tap});

  /// The tap whose card is being assigned.
  final NfcTap tap;

  @override
  ConsumerState<AssignCardSheet> createState() => _AssignCardSheetState();
}

class _AssignCardSheetState extends ConsumerState<AssignCardSheet> {
  final _search = TextEditingController();
  List<StaffPick> _found = const [];
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Looks up staff by number or name. An empty search asks for text first.
  Future<void> _find() async {
    final text = _search.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Type a staff number or name to search.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final found = await ref.read(nfcApiProvider).searchStaff(text);
      if (mounted) setState(() => _found = found);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Gives the card to [pick], after confirming (twice when it is being moved from someone else).
  Future<void> _give(StaffPick pick) async {
    final tap = widget.tap;
    final moving = tap.holderStaffId != null;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(moving ? 'Move this card?' : 'Give this card?'),
        content: Text(
          moving
              ? 'This card belongs to ${tap.holderName}. It goes back to stock and then to ${pick.name} (${pick.staffNumber}).'
              : 'Give ${tap.cardNumber ?? 'this chip'} to ${pick.name} (${pick.staffNumber})?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(moving ? 'Move card' : 'Give card')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _runAssign(pick);
      if (mounted) {
        showIgongoToast(context, 'Card given to ${pick.name}.');
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The API steps: register an unknown chip, return a moved card to stock, then give it out.
  Future<void> _runAssign(StaffPick pick) async {
    final api = ref.read(nfcApiProvider);
    final tap = widget.tap;
    // Step 1: a chip nobody registered becomes a new card first.
    var cardId = tap.cardId;
    if (cardId == null) {
      final uid = tap.uid;
      if (uid == null) throw const ApiException(0, 'bad_request', 'Tap the chip to register it. A typed number cannot register a new card.');
      cardId = await api.registerChip(uid);
    }
    // Step 2: a card that is held goes back to stock first.
    if (tap.holderStaffId != null) await api.resetCard(cardId);
    // Step 3: give it to the person picked.
    await api.issue(cardId, pick.staffId);
  }

  @override
  Widget build(BuildContext context) {
    final tap = widget.tap;
    final p = context.palette;
    final holder = tap.holderName;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: IgongoSpace.lg,
          right: IgongoSpace.lg,
          top: IgongoSpace.lg,
          bottom: MediaQuery.viewInsetsOf(context).bottom + IgongoSpace.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: IgongoSpace.md,
          children: [
            // Who holds it now, so the person can see before reassigning.
            Text(
              holder == null ? 'Assign this card' : 'Held by $holder',
              style: context.text.titleLarge,
            ),
            Text(
              holder == null
                  ? 'Card ${tap.cardNumber ?? 'not yet registered'} · pick the person it goes to.'
                  : 'Card ${tap.cardNumber ?? ''} belongs to ${tap.holderName} (${tap.holderNumber ?? ''}). You can move it to someone else.',
              style: TextStyle(color: p.textMuted),
            ),
            IgongoField(label: 'Staff name or number', controller: _search, onSubmitted: (_) => _find()),
            IgongoButton(label: _busy ? 'Searching…' : 'Search staff', expand: true, variant: ButtonVariant.secondary, onPressed: _busy ? null : _find),
            if (_error != null) Text(_error!, style: TextStyle(color: p.error)),
            // Results: empty means nothing matched yet, so say so.
            if (_found.isEmpty && !_busy && _search.text.trim().isNotEmpty && _error == null)
              Text('No staff match that search.', style: TextStyle(color: p.textMuted)),
            for (final s in _found)
              IgongoButton(
                label: '${s.name} · ${s.staffNumber}${s.department == null ? '' : ' · ${s.department}'}',
                variant: ButtonVariant.secondary,
                expand: true,
                onPressed: _busy ? null : () => _give(s),
              ),
          ],
        ),
      ),
    );
  }
}
