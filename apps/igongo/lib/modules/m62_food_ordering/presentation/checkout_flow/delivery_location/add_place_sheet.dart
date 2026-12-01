// The "add a place" sheet: the guest names a room, suite or outdoor spot,
// picks its zone and taps the map for the exact point, then saves it as their
// place. The saved place is one place, so saving replaces the one before.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/button/igongo_button.dart';
import '../../../../../shared/ui/toast/igongo_toast.dart';
import '../../../application/orders_providers.dart';
import '../../../application/saved_pin_providers.dart';
import '../../../domain/delivery_pin.dart';
import '../../../domain/delivery_zone.dart';
import '../../map/delivery_pin_map.dart';

/// Opens the add-place sheet. Returns true when a place was saved.
Future<bool?> showAddPlaceSheet(BuildContext context) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  backgroundColor: context.palette.background,
  builder: (_) => const AddPlaceSheet(),
);

/// The sheet's form: the place's name, its zone, and its point on the map.
class AddPlaceSheet extends ConsumerStatefulWidget {
  /// Creates the sheet.
  const AddPlaceSheet({super.key});

  @override
  ConsumerState<AddPlaceSheet> createState() => _AddPlaceSheetState();
}

class _AddPlaceSheetState extends ConsumerState<AddPlaceSheet> {
  /// The place's name as the guest types it, such as "Cottage 4".
  final _name = TextEditingController();

  /// The zone the place is in, or null until chosen.
  String? _zone;

  /// The point tapped on the map, or null until tapped.
  DeliveryPin? _pin;

  /// True while the save call runs, so a second tap does nothing.
  bool _saving = false;

  @override
  void dispose() {
    // Step 1: release the name field.
    _name.dispose();
    super.dispose();
  }

  /// Saves the place, then closes the sheet with true. Says so when the save fails.
  Future<void> _save() async {
    // Step 1: everything must be set before saving.
    final name = _name.text.trim();
    final zone = _zone;
    final point = _pin;
    if (_saving || name.isEmpty || zone == null || point == null) return;
    setState(() => _saving = true);
    // Step 2: send the place as the guest's saved place, then refresh it everywhere it is read.
    try {
      await ref.read(savedPinApiProvider).save(DeliveryPin(label: name, zone: zone, lat: point.lat, lng: point.lng));
      ref.invalidate(savedPinProvider);
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      // Step 3: a failed save keeps the sheet open with a message.
      if (mounted) showIgongoToast(context, 'Could not save this place. Try again.');
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final zones = ref.watch(zonesProvider).valueOrNull ?? const <DeliveryZone>[];
    final canSave = !_saving && _name.text.trim().isNotEmpty && _zone != null && _pin != null;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: IgongoSpace.lg,
          right: IgongoSpace.lg,
          top: IgongoSpace.lg,
          bottom: MediaQuery.viewInsetsOf(context).bottom + IgongoSpace.lg,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Step 1: the heading.
              Text('Add new room, suite, or outdoor spot', style: context.text.titleSmall),
              const SizedBox(height: IgongoSpace.md),
              // Step 2: the place's name.
              TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Name of the place', hintText: 'For example: Cottage 4'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: IgongoSpace.md),
              // Step 3: the zone, one choice per zone the super admin set.
              Text('Delivery zone', style: context.text.labelSmall?.copyWith(color: palette.textMuted)),
              const SizedBox(height: IgongoSpace.xs),
              Wrap(
                spacing: IgongoSpace.sm,
                runSpacing: IgongoSpace.sm,
                children: [
                  for (final z in zones)
                    ChoiceChip(
                      label: Text(z.name),
                      selected: _zone == z.zone,
                      onSelected: (_) => setState(() => _zone = z.zone),
                    ),
                ],
              ),
              const SizedBox(height: IgongoSpace.md),
              // Step 4: the exact point on the map, tapped by the guest.
              DeliveryPinMap(
                pin: _pin,
                onPinned: (lat, lng) =>
                    setState(() => _pin = DeliveryPin(label: _name.text.trim(), zone: _zone, lat: lat, lng: lng)),
              ),
              const SizedBox(height: IgongoSpace.lg),
              // Step 5: save.
              IgongoButton(label: 'Save place', icon: Icons.check, expand: true, onPressed: canSave ? _save : null),
            ],
          ),
        ),
      ),
    );
  }
}
