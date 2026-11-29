// The guest Wi-Fi dialog: shows the network name and its password, as the super admin set them.
// Opened from the round Wi-Fi button in the guest Home top bar. Copy and sizes come from the theme and the app text only.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the Wi-Fi network name and password in a dialog. An empty password means an open network.
Future<void> showGuestWifiDialog(BuildContext context, {required String network, required String password}) {
  // Step 1: a dialog with the network and, when there is one, the password.
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Guest High-Speed Wi-Fi'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step 1a: the network name, as the super admin typed it.
          Text('Network: $network'),
          const SizedBox(height: IgongoSpace.xs),
          // Step 1b: the password, or a note that none is needed for an open network.
          Text(password.isEmpty ? 'No password needed.' : 'Password: $password'),
        ],
      ),
      actions: [
        // Step 2: a single Close button that dismisses the dialog.
        TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Close')),
      ],
    ),
  );
}
