// The food order behind a delivery, as the guest's tracker shows it: the lines
// as ordered, the money, who paid, and where the rider takes it.

import '../../../shared/api/api_client.dart';

/// One line on the tracker: what was ordered and what it cost.
class TrackOrderLine {
  /// Creates the line.
  const TrackOrderLine({required this.name, required this.quantity, required this.lineTotal, required this.options});

  /// Reads it from the API's JSON.
  factory TrackOrderLine.fromJson(Json json) => TrackOrderLine(
    name: '${json['name']}',
    quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    lineTotal: (json['lineTotal'] as num?)?.toInt() ?? 0,
    options: [for (final o in (json['options'] as List?) ?? const []) '$o'],
  );

  /// The item's name as ordered.
  final String name;

  /// How many.
  final int quantity;

  /// The line's total in whole shillings.
  final int lineTotal;

  /// The options picked, such as "1 kg".
  final List<String> options;
}

/// The order's lines, money and room, as the tracker shows them.
class TrackOrder {
  /// Creates the order details.
  const TrackOrder({
    required this.lines,
    required this.total,
    required this.paid,
    required this.paidBy,
    required this.room,
    required this.notes,
    required this.receiptId,
  });

  /// Reads it from the API's JSON.
  factory TrackOrder.fromJson(Json json) => TrackOrder(
    lines: [for (final l in (json['lines'] as List?) ?? const []) TrackOrderLine.fromJson(l as Json)],
    total: (json['total'] as num?)?.toInt() ?? 0,
    paid: (json['paid'] as num?)?.toInt() ?? 0,
    paidBy: json['paidBy'] as String?,
    room: json['room'] as String?,
    notes: json['notes'] as String?,
    receiptId: json['receiptId'] as String?,
  );

  /// The lines as ordered.
  final List<TrackOrderLine> lines;

  /// The order's total in whole shillings, VAT included.
  final int total;

  /// Already paid, in whole shillings.
  final int paid;

  /// The payment method that paid it, such as `mtn_momo`, or null when nothing is paid yet.
  final String? paidBy;

  /// The room the order goes to, or null.
  final String? room;

  /// The guest's notes for the order, or null.
  final String? notes;

  /// The payment whose receipt the guest can open (its ID), or null when nothing is paid yet.
  final String? receiptId;
}
