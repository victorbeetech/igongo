// Checks the kitchen note: the heat comes first, then the guest's own words.

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/modules/m62_food_ordering/domain/spice_level.dart';

void main() {
  test('the heat alone when there are no instructions', () {
    expect(kitchenNote(SpiceLevel.mild, ''), 'Spice: Mild');
    expect(kitchenNote(SpiceLevel.mild, '   '), 'Spice: Mild');
  });

  test('the heat then the guest words', () {
    expect(kitchenNote(SpiceLevel.hot, ' no onion '), 'Spice: Hot Chili. no onion');
  });

  test('every level has its label', () {
    expect(SpiceLevel.notSpicy.label, 'Not Spicy');
    expect(SpiceLevel.hot.label, 'Hot Chili');
  });
}
