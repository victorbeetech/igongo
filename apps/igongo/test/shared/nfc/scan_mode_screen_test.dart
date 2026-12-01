// Opens and closes the scan screen (and its typed-number dialog) without
// errors, with the reader loop still running when the screen closes. This
// guards the dispose path that used `ref` after the widget was torn down.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/shared/api/api_client.dart';
import 'package:igongo/shared/nfc/nfc_provider.dart';
import 'package:igongo/shared/nfc/nfc_reader.dart';
import 'package:igongo/shared/nfc/scan_mode.dart';
import 'package:igongo/shared/nfc/scan_mode_screen.dart';
import 'package:igongo/shared/session/session_controller.dart';
import 'package:igongo/shared/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

/// A reader that never returns a tap until cancelled, so the loop is live when the screen closes.
class _WaitingReader implements NfcReader {
  /// How many times cancel was called.
  int cancels = 0;

  /// The pending read: completed with null by cancel, so no timer is left behind.
  Completer<String?>? _pending;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<String?> readUid({String prompt = 'Hold the card near the phone'}) {
    _pending = Completer<String?>();
    return _pending!.future;
  }

  @override
  Future<void> cancel() async {
    cancels++;
    if (_pending != null && !_pending!.isCompleted) _pending!.complete(null);
  }
}

void main() {
  testWidgets('opens the enrol screen, starts the reader, and closes without errors', (tester) async {
    final reader = _WaitingReader();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          nfcReaderProvider.overrideWithValue(reader),
          apiClientProvider.overrideWithValue(ApiClient(baseUrl: 'http://test.invalid', token: () => null)),
        ],
        child: MaterialApp(
          theme: IgongoTheme.light,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ScanModeScreen(mode: ScanMode.enrol))),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // Step 1: open the screen and start scanning.
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Enrol cards'), findsWidgets);
    await tester.tap(find.text('Start scanning'));
    await tester.pump();
    expect(find.text('Stop scanning'), findsOneWidget);

    // Step 2: open the typed-number dialog and cancel it.
    await tester.tap(find.text('Type the card number instead'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Step 3: leave the screen while the reader loop is still waiting.
    Navigator.of(tester.element(find.byType(ScanModeScreen))).pop();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(ScanModeScreen), findsNothing);
    expect(reader.cancels, greaterThanOrEqualTo(1));
  });
}
