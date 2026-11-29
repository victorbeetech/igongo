// WhatsappIcon: draws the green WhatsApp SVG at the requested size. The guest's one
// WhatsApp button is the floating button in the bottom corner. The button only shows
// once the super admin has set a number, so the test sets a fixture number.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:igongo/shared/contact/whatsapp_float_button.dart';
import 'package:igongo/shared/contact/whatsapp_number.dart';
import 'package:igongo/shared/ui/whatsapp/whatsapp_icon.dart';

import '../../support/pump_component.dart';

void main() {
  bothModes('draws the WhatsApp icon at the given size', (tester, dark) async {
    await pumpComponent(tester, const WhatsappIcon(size: 32), dark: dark);
    final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(svg.width, 32);
    expect(svg.height, 32);
    expect(find.bySemanticsLabel('WhatsApp'), findsOneWidget);
  });

  bothModes('the WhatsApp button is one floating button with the WhatsApp icon', (tester, dark) async {
    // A fixture number (not the hotel's), so the button is shown.
    await pumpComponent(
      tester,
      ProviderScope(
        overrides: [whatsappNumberProvider.overrideWith((ref) async => '256700000000')],
        child: const WhatsappFloatButton(),
      ),
      dark: dark,
    );
    await tester.pump();
    expect(find.byType(WhatsappIcon), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.byIcon(Icons.chat_bubble_outline), findsNothing);
  });

  bothModes('the WhatsApp button is hidden when no number is set', (tester, dark) async {
    // No number from the super admin: the button must not appear at all.
    await pumpComponent(
      tester,
      ProviderScope(
        overrides: [whatsappNumberProvider.overrideWith((ref) async => null)],
        child: const WhatsappFloatButton(),
      ),
      dark: dark,
    );
    await tester.pump();
    expect(find.byType(FloatingActionButton), findsNothing);
  });
}
