// What one tap did in the current scan mode: the result card's words, its
// tone (done, already, error or needs-a-card) and the tap it came from. A
// running list of these is the screen's "recent taps".

import 'nfc_tap.dart';

/// How a tap turned out. Drives the card's colour and feedback.
enum OutcomeTone {
  /// The action happened.
  done,

  /// The action was already done (such as a second meal today).
  already,

  /// The action was refused or the lookup failed.
  error,

  /// The chip is not assigned to anyone, so the person must assign it first.
  needsCard;
}

/// One result: the words for the card, its tone, and the tap it came from.
class ScanOutcome {
  /// Creates an outcome.
  const ScanOutcome({required this.tone, required this.title, required this.detail, required this.tap, required this.at});

  /// How it turned out.
  final OutcomeTone tone;

  /// The bold line, such as "Sam ate lunch".
  final String title;

  /// The line under it, such as the time or the server's message.
  final String detail;

  /// The tap that caused it (for assigning, reassigning and the list).
  final NfcTap tap;

  /// When it happened, on the phone's clock.
  final DateTime at;
}
