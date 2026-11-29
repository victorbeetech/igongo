// The stages a food order goes through, as the guest sees them on the
// tracker. The words change with the order type (a delivery goes out, a
// takeaway is picked up, a dine-in is served at the table).

/// Where an order is on the tracker: how many stages are done (0 to 3), or cancelled or waiting for payment.
enum OrderProgress {
  /// Waiting for the guest's payment.
  awaitingPayment,

  /// The kitchen has the order (stage 1 done).
  received,

  /// The kitchen is preparing it (stage 2 done when it is ready).
  preparing,

  /// Ready and on its way, or ready to collect or serve (stage 3).
  ready,

  /// Served or delivered (all stages done).
  delivered,

  /// Cancelled.
  cancelled,
}

/// Reads the API's order status [status] into a progress step.
OrderProgress progressOf(String status) => switch (status) {
  'awaiting_payment' => OrderProgress.awaitingPayment,
  'received' => OrderProgress.received,
  'preparing' => OrderProgress.preparing,
  'ready' || 'on_the_way' => OrderProgress.ready,
  'delivered' => OrderProgress.delivered,
  'cancelled' => OrderProgress.cancelled,
  // An unknown status shows as received, the first stage the kitchen sets.
  _ => OrderProgress.received,
};

/// The three stage titles for order type [type]: out for delivery, ready to collect, and so on.
({String ready, String done}) stageWordsOf(String type) => switch (type) {
  'delivery' => (ready: 'Out for delivery', done: 'Delivered to your place'),
  'room_service' => (ready: 'On its way to your room', done: 'Delivered to your room'),
  'dine_in' => (ready: 'Ready to serve', done: 'Served at your table'),
  'takeaway' => (ready: 'Ready for pickup', done: 'Picked up'),
  'pre_order' => (ready: 'Ready for when you arrive', done: 'Served'),
  _ => (ready: 'Ready', done: 'Served'),
};

/// Words for a type's place: where the food goes, for the tracker and summaries.
String placeWordsOf(String type, String place) => switch (type) {
  'room_service' => 'Room $place',
  'dine_in' => 'Table $place',
  'delivery' => place,
  'takeaway' => 'Takeaway pickup',
  _ => place.isEmpty ? 'Your arrival time' : place,
};
