// Tests for turning the number the super admin types into the digits a wa.me link needs.

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/shared/contact/whatsapp_digits.dart';

void main() {
  test('a local number with a leading 0 gets the country code 256', () {
    expect(whatsappDigits('0700 000 000'), '256700000000');
  });

  test('a number with a plus sign and dashes keeps only its digits', () {
    expect(whatsappDigits('+256-700-000-000'), '256700000000');
  });

  test('an empty value gives no digits, so the buttons stay hidden', () {
    expect(whatsappDigits('   '), '');
  });
}
