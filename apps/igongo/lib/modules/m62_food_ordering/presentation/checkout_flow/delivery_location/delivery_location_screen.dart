// Step 1 of checkout: choose where the order is delivered. The places come
// from the guest's saved place (live) and the delivery zones the super admin
// set (live). Nothing here is sample data: each list shows its own loading,
// empty and error states.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/format/ugx.dart';
import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/button/igongo_button.dart';
import '../../../application/checkout_draft_provider.dart';
import '../../../application/orders_providers.dart';
import '../../../application/saved_pin_providers.dart';
import '../../../domain/delivery_choice.dart';
import '../../../domain/delivery_pin.dart';
import '../../../domain/delivery_zone.dart';
import '../checkout_app_bar.dart';
import 'add_place_button.dart';
import 'add_place_sheet.dart';
import 'checkout_three_step_indicator.dart';
import 'delivery_location_bottom_bar.dart';
import 'delivery_option_tile.dart';
import 'runner_instructions_card.dart';
import 'standard_delivery_banner.dart';

/// The key of the saved-place option in the list. Zone options use `zone:KEY`.
const String _savedPlaceKey = 'saved-place';

/// The delivery location step. [onDeliver] runs when the guest taps the button; the payment step is not built yet.
class DeliveryLocationScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const DeliveryLocationScreen({super.key, required this.onDeliver});

  /// Called with the guest's choice when they continue.
  final ValueChanged<DeliveryChoice> onDeliver;

  @override
  ConsumerState<DeliveryLocationScreen> createState() => _DeliveryLocationScreenState();
}

class _DeliveryLocationScreenState extends ConsumerState<DeliveryLocationScreen> {
  /// The runner note the guest types or fills from the chips.
  final _note = TextEditingController();

  /// The option the guest tapped, or null to use the default choice.
  String? _chosen;

  @override
  void dispose() {
    // Step 1: release the note controller when the screen closes.
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final draft = ref.watch(checkoutDraftProvider);
    final saved = ref.watch(savedPinProvider);
    final zones = ref.watch(zonesProvider);
    return Scaffold(
      backgroundColor: palette.background,
      appBar: const CheckoutAppBar(title: 'Guest Details & Preferences'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.sm, IgongoSpace.lg, IgongoSpace.xxl),
        children: [
          // Step 1: the three-step indicator, on the first step.
          const CheckoutThreeStepIndicator(currentStep: 1),
          const SizedBox(height: IgongoSpace.lg),
          Text('Select delivery location', style: context.text.headlineSmall?.copyWith(fontFamily: IgongoFonts.brand)),
          const SizedBox(height: IgongoSpace.xs),
          Text(
            'Where shall we bring your fresh culinary order?',
            style: context.text.bodyMedium?.copyWith(color: palette.textMuted),
          ),
          const SizedBox(height: IgongoSpace.lg),
          // Step 2: the zones, with the banner for the chosen zone.
          ...zones.when(
            loading: () => [const _ListLoading()],
            error: (e, _) => [_ListError(onRetry: () => ref.invalidate(zonesProvider))],
            data: (list) => _zoneWidgets(list, saved.valueOrNull, draft),
          ),
          const SizedBox(height: IgongoSpace.md),
          // Step 3: add a place (room, suite or outdoor spot); the sheet saves it as the guest's place.
          AddPlaceButton(
            onTap: () async {
              final saved = await showAddPlaceSheet(context);
              if (saved == true && mounted) setState(() => _chosen = _savedPlaceKey);
            },
          ),
          const SizedBox(height: IgongoSpace.lg),
          // Step 4: the runner's instructions and contact.
          RunnerInstructionsCard(controller: _note, contactNumber: null),
        ],
      ),
      bottomNavigationBar: zones.maybeWhen(
        data: (list) {
          final choice = _effectiveChoice(list, saved.valueOrNull);
          final zone = _zoneFor(list, choice);
          final canGo = choice != null;
          return DeliveryLocationBottomBar(
            itemCount: _itemCount(draft),
            itemsTotalLabel: ugx(draft?.subtotal ?? 0),
            deliveryLabel: zone == null || zone.fee == 0 ? 'Free delivery' : 'Delivery ${ugx(zone.fee)}',
            canContinue: canGo,
            onContinue: () => widget.onDeliver(_choiceFor(choice!, list, saved.valueOrNull)),
          );
        },
        orElse: () => null,
      ),
    );
  }

  /// How many dishes the order holds: the sum of each line's quantity.
  static int _itemCount(CheckoutDraft? draft) => draft == null ? 0 : draft.lines.fold(0, (n, l) => n + l.quantity);

  /// Turns the chosen option key into the delivery choice the checkout sheet reads.
  DeliveryChoice _choiceFor(String key, List<DeliveryZone> zones, DeliveryPin? saved) {
    // Step 1: the saved place carries its zone, rider words and map point.
    if (key == _savedPlaceKey && saved != null) {
      return DeliveryChoice(zone: saved.zone, place: saved.label, pin: saved);
    }
    // Step 2: a zone option uses the zone's name as the place words, with no map point yet.
    final zone = _zoneFor(zones, key);
    return DeliveryChoice(zone: zone?.zone, place: zone?.name ?? '');
  }

  /// The option the guest ends up on: their tap, else their saved place, else the first zone.
  String? _effectiveChoice(List<DeliveryZone> zones, DeliveryPin? saved) {
    if (_chosen != null) return _chosen;
    if (saved != null) return _savedPlaceKey;
    return zones.isEmpty ? null : 'zone:${zones.first.zone}';
  }

  /// The zone behind a `zone:KEY` option, or null.
  DeliveryZone? _zoneFor(List<DeliveryZone> zones, String? choice) {
    if (choice == null || !choice.startsWith('zone:')) return null;
    final key = choice.substring('zone:'.length);
    for (final z in zones) {
      if (z.zone == key) return z;
    }
    return null;
  }

  /// The standard resort delivery when nothing else is chosen: the first complimentary zone, else the first zone.
  static DeliveryZone? _standardZone(List<DeliveryZone> zones) {
    for (final z in zones) {
      if (z.fee == 0) return z;
    }
    return zones.isEmpty ? null : zones.first;
  }

  /// Builds the banner, the saved place and one card per zone.
  List<Widget> _zoneWidgets(List<DeliveryZone> zones, DeliveryPin? saved, CheckoutDraft? draft) {
    final palette = context.palette;
    final choice = _effectiveChoice(zones, saved);
    final zone = _zoneFor(zones, choice);
    final bannerZone = zone ?? _zoneFor(zones, saved == null ? null : 'zone:${saved.zone}') ?? _standardZone(zones);
    // Step 1: no zones and no saved place means the guest cannot be delivered to yet.
    if (zones.isEmpty && saved == null) {
      return [
        Text('No delivery zones are set yet.', style: context.text.bodyMedium?.copyWith(color: palette.textMuted)),
      ];
    }
    return [
      // Step 2: the banner shows the standard delivery's fee and time: the chosen zone, else the saved place's zone, else the first zone.
      if (bannerZone != null) StandardDeliveryBanner(fee: bannerZone.fee, minutes: bannerZone.minutes),
      if (bannerZone != null) const SizedBox(height: IgongoSpace.md),
      // Step 3: the saved place first, when the guest has one.
      if (saved != null) ...[
        DeliveryOptionTile(
          title: saved.label,
          detail: 'Your saved place',
          badge: 'Default stay',
          selected: choice == _savedPlaceKey,
          onTap: () => setState(() => _chosen = _savedPlaceKey),
        ),
        const SizedBox(height: IgongoSpace.md),
      ],
      // Step 4: one card per zone the super admin set, with its fee.
      for (final z in zones) ...[
        DeliveryOptionTile(
          title: 'External delivery in ${z.name}',
          detail:
              '${z.minutes > 0 ? '${z.minutes} mins' : 'Time set by zone'} • ${z.fee == 0 ? 'Complimentary' : ugx(z.fee)}',
          badge: z.fee == 0 ? null : ugx(z.fee),
          badgeIsPrice: true,
          selected: choice == 'zone:${z.zone}',
          onTap: () => setState(() => _chosen = 'zone:${z.zone}'),
        ),
        const SizedBox(height: IgongoSpace.md),
      ],
      // Step 5: the total is read in the bottom bar; nothing else here.
      if (draft == null || draft.lines.isEmpty)
        Text('Your basket is empty.', style: context.text.bodySmall?.copyWith(color: palette.textMuted)),
    ];
  }
}

/// A small loading indicator while the zones load.
class _ListLoading extends StatelessWidget {
  /// Creates the indicator.
  const _ListLoading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: IgongoSpace.xl),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

/// The message and retry button when the zones fail to load.
class _ListError extends StatelessWidget {
  /// Creates the message with [onRetry].
  const _ListError({required this.onRetry});

  /// Reloads the zones.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Could not load delivery places.', style: context.text.bodyMedium),
        const SizedBox(height: IgongoSpace.sm),
        IgongoButton(label: 'Try again', icon: Icons.refresh, onPressed: onRetry),
      ],
    );
  }
}
