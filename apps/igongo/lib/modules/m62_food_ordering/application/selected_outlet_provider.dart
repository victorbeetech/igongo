// The venue the guest is browsing on the Food tab. It is only the choice of
// venue on screen: it is not an order and is not saved. Until the guest picks
// one, the first venue shows.

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the key of the venue chosen on the Food tab (null until one is picked).
class SelectedOutletController extends Notifier<String?> {
  @override
  String? build() => null;

  /// Chooses the venue with the key [outlet].
  void choose(String outlet) => state = outlet;
}

/// The venue chosen on the Food tab, or null to show the first venue.
final selectedOutletProvider = NotifierProvider<SelectedOutletController, String?>(SelectedOutletController.new);
