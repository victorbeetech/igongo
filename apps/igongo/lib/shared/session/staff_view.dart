// Which app a staff member is looking at right now: the guest app or the staff app.
// Staff sign in and see the guest app, as anyone does. The Me screen has a
// switch tile that opens the staff app. The choice is kept only for this run:
// every sign-in starts in the guest app again.

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// True when a staff member has switched to the staff app. False (the guest app) by default.
final staffViewProvider = StateProvider<bool>((ref) => false);
