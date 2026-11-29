// Decides which app a signed-in person sees: the guest app or the staff app.
// It is one rule, used by the shell, the tab bar and the Me screen.

import 'session.dart';

/// True when this person should see the guest app.
///
/// - Nobody signed in: not the guest app (the sign-in screens decide).
/// - The super admin: never the guest app.
/// - A guest (no staff role): always the guest app.
/// - Staff: the guest app until they switch on the Me screen ([staffView] false).
bool showsGuestApp(Session? session, {required bool staffView}) {
  // Step 1: no one signed in, or the super admin, never sees the guest app.
  if (session == null || session.isSuperAdmin) return false;
  // Step 2: a guest always sees it; staff see it until they switch to the staff app.
  return !session.isStaff || !staffView;
}
