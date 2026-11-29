// Opens the services list, where a guest picks a service and books it. Every service
// goes through the same booking screens, whatever its booking type.

import 'package:material_ui/material_ui.dart';

import '../bookings/presentation/book_screen.dart';
import '../catalog/catalog.dart';
import 'services_place.dart';

/// Opens the services list (the booking screen for the services catalogue) from [context].
void openServiceList(BuildContext context, ScreenContext screen) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BookScreen(screen, servicesPlace)));
}
