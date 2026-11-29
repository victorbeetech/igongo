// The receipts module's public entry points for other modules: the guest's
// receipt ticket, its list provider and its model. Other modules import this
// file, never the screens or providers behind it.

export 'application/my_receipts_provider.dart' show myReceiptsProvider;
export 'domain/guest_receipt.dart' show GuestReceipt;
export 'presentation/receipt_detail/receipt_detail_screen.dart' show ReceiptDetailScreen;
