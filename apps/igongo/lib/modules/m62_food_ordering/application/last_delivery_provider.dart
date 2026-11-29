// The zone and place of the guest's last delivery, so checkout can fill them in
// next time. The guest still confirms the location each time. Kept in memory
// only (it is not saved to the server).

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the zone and place of the last delivery.
class LastDelivery extends Notifier<({String? zone, String place})> {
  @override
  ({String? zone, String place}) build() => (zone: null, place: '');

  /// Remembers [zone] and [place].
  void set(String? zone, String place) => state = (zone: zone, place: place);
}

/// The last delivery location (zone and place).
final lastDeliveryProvider = NotifierProvider<LastDelivery, ({String? zone, String place})>(LastDelivery.new);
