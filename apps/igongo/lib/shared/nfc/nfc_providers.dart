// The providers the NFC scan screens read: the API calls, built on the
// app's shared API client (which carries the signed-in token).

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../session/session_controller.dart';
import 'nfc_api.dart';

/// The NFC scan calls, on the signed-in API client.
final nfcApiProvider = Provider<NfcApi>((ref) => NfcApi(ref.watch(apiClientProvider)));
