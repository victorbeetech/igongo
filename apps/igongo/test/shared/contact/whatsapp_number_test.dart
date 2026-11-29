// Tests for turning the number the super admin types into the digits a wa.me link needs.

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/shared/contact/whatsapp_number.dart';

void main() {
  test('a local number with a leading 0 gets the country code 256', () {
    expect(whatsappDigits('0793 128 137'), '256793128137');
  });

  test('a number with a plus sign and dashes keeps only its digits', () {
    expect(whatsappDigits('+256-793-128-137'), '256793128137');
  });

  test('an empty or non-number value gives no digits, so no number is used', () {
    expect(whatsappDigits(''), '');
    expect(whatsappDigits('   '), '');
  });

  test('a Uganda number is shown in groups of three after the plus sign', () {
    expect(whatsappDisplay('256772123456'), '+256 772 123 456');
  });

  test('another length is shown with the plus sign only', () {
    expect(whatsappDisplay('4412345'), '+4412345');
  });
}
