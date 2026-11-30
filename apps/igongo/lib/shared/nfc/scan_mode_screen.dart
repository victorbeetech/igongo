// The scan screen for one mode. The banner always says which mode is on and
// what each tap does. "Start scanning" reads cards one after another until
// "Stop" or leaving the screen; each tap runs the mode and adds a result card
// to the list. A card can also be typed in when the chip cannot be read.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api_exception.dart';
import '../theme/theme.dart';
import '../ui/button/igongo_button.dart';
import '../ui/card/igongo_card.dart';
import 'manual_card_entry.dart';
import 'nfc_api.dart';
import 'nfc_provider.dart';
import 'nfc_providers.dart';
import 'nfc_reader.dart';
import 'nfc_tap.dart';
import 'scan_actions.dart';
import 'scan_mode.dart';
import 'scan_outcome.dart';
import 'scan_result_card.dart';

/// Most recent results kept on screen.
const _recentLimit = 20;

/// The scan screen for [mode].
class ScanModeScreen extends ConsumerStatefulWidget {
  /// Creates the screen for [mode].
  const ScanModeScreen({super.key, required this.mode});

  /// What every tap does on this screen.
  final ScanMode mode;

  @override
  ConsumerState<ScanModeScreen> createState() => _ScanModeScreenState();
}

class _ScanModeScreenState extends ConsumerState<ScanModeScreen> {
  /// True while the reader is waiting for or handling taps.
  bool _running = false;

  /// True while one tap is being looked up and acted on.
  bool _busy = false;

  /// Newest first.
  final List<ScanOutcome> _recent = [];

  /// A message when NFC cannot run on this phone (the manual entry still works).
  String? _notice;

  /// The reader, read once when the screen opens. Dispose uses this, never `ref`,
  /// because `ref` cannot be used while the widget is being torn down.
  late final NfcReader _reader;

  /// The API calls, also read once so a tap that finishes late never touches `ref`.
  late final NfcApi _api;

  @override
  void initState() {
    super.initState();
    _reader = ref.read(nfcReaderProvider);
    _api = ref.read(nfcApiProvider);
  }

  @override
  void dispose() {
    // Step 1: stop the reader loop and cancel any pending read, using the saved reader.
    _running = false;
    unawaited(_reader.cancel());
    super.dispose();
  }

  /// Reads taps one after another until stopped.
  Future<void> _start() async {
    final reader = _reader;
    // Step 1: NFC must be on. If not, say so and keep the manual entry open.
    if (!await reader.isAvailable()) {
      setState(() => _notice = 'NFC is off or missing on this phone. Switch NFC on in the phone settings, or type the card number.');
      return;
    }
    setState(() {
      _running = true;
      _notice = null;
    });
    // Step 2: one tap per loop turn, until stopped or the screen closes.
    while (_running && mounted) {
      final uid = await reader.readUid(prompt: '${widget.mode.label}: hold the card near the phone');
      if (uid == null || !mounted || !_running) break;
      await _handle(NfcTap(kind: NfcTapKind.unknown, uid: uid));
    }
    if (mounted) setState(() => _running = false);
  }

  /// Stops reading taps.
  void _stop() {
    _running = false;
    unawaited(_reader.cancel());
    setState(() {});
  }

  /// Looks up a tap, runs the mode on it, and adds the result to the list.
  Future<void> _handle(NfcTap seen) async {
    setState(() => _busy = true);
    final api = _api;
    try {
      // Step 3: the tap lookup. Then the mode's own action.
      final tap = seen.uid != null ? await api.tap(uid: seen.uid) : seen;
      final outcome = await performScan(widget.mode, tap, api, now: DateTime.now());
      // Step 4: feedback on the phone: a click, and a light tap for a good result.
      unawaited(SystemSound.play(SystemSoundType.click));
      if (outcome.tone == OutcomeTone.done) unawaited(HapticFeedback.lightImpact());
      _add(outcome);
    } on ApiException catch (e) {
      _add(ScanOutcome(tone: OutcomeTone.error, title: 'Tap not read', detail: e.message, tap: seen, at: DateTime.now()));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Types a card number instead of tapping, and runs the same flow.
  Future<void> _typeCard() async {
    final number = await askCardNumber(context);
    if (number == null || !mounted) return;
    setState(() => _busy = true);
    final api = _api;
    try {
      final tap = await api.tap(cardNumber: number);
      final outcome = await performScan(widget.mode, tap, api, now: DateTime.now());
      _add(outcome);
    } on ApiException catch (e) {
      _add(ScanOutcome(tone: OutcomeTone.error, title: 'Card not found', detail: e.message, tap: const NfcTap(kind: NfcTapKind.unknown), at: DateTime.now()));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Puts a result at the top of the list, keeping only the newest few.
  void _add(ScanOutcome outcome) {
    if (!mounted) return;
    setState(() {
      _recent.insert(0, outcome);
      if (_recent.length > _recentLimit) _recent.removeRange(_recentLimit, _recent.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    final mode = widget.mode;
    final p = context.palette;
    return Scaffold(
      appBar: AppBar(title: Text(mode.label)),
      body: ListView(
        padding: const EdgeInsets.all(IgongoSpace.lg),
        children: [
          // The banner: the mode and what each tap does, always visible.
          IgongoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: IgongoSpace.xs,
              children: [
                Row(
                  children: [
                    Icon(mode.icon, color: p.primary),
                    const SizedBox(width: IgongoSpace.sm),
                    Expanded(child: Text('Mode: ${mode.label}', style: context.text.titleMedium)),
                  ],
                ),
                Text(mode.help, style: TextStyle(color: p.textMuted)),
                Text(_running ? (_busy ? 'Reading a card…' : 'Scanning. Hold a card near the phone.') : 'Not scanning.',
                    style: TextStyle(color: _running ? p.success : p.textMuted)),
              ],
            ),
          ),
          const SizedBox(height: IgongoSpace.md),
          // The controls: scan or stop, and the typed-number fallback.
          IgongoButton(
            label: _running ? 'Stop scanning' : 'Start scanning',
            icon: Icons.contactless_outlined,
            variant: _running ? ButtonVariant.secondary : ButtonVariant.primary,
            expand: true,
            onPressed: _running ? _stop : _start,
          ),
          const SizedBox(height: IgongoSpace.sm),
          IgongoButton(
            label: 'Type the card number instead',
            variant: ButtonVariant.secondary,
            expand: true,
            onPressed: _busy ? null : _typeCard,
          ),
          if (_notice != null) ...[
            const SizedBox(height: IgongoSpace.md),
            Text(_notice!, style: TextStyle(color: p.error)),
          ],
          // The recent taps, newest first. Empty says how to start.
          const SizedBox(height: IgongoSpace.lg),
          Text('Recent taps', style: context.text.titleMedium),
          const SizedBox(height: IgongoSpace.sm),
          if (_recent.isEmpty) Text('No taps yet in this session.', style: TextStyle(color: p.textMuted)),
          for (final o in _recent)
            Padding(
              padding: const EdgeInsets.only(bottom: IgongoSpace.sm),
              child: ScanResultCard(outcome: o, showAssign: mode == ScanMode.lookUp),
            ),
        ],
      ),
    );
  }
}
