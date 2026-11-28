// Hand-made screens that live in the app rather than in a generated module file.
// A screen here replaces its shared layout when the module has no override of its own
// (see screen_page.dart). Keyed by screen id, such as S01-11.

import '../../modules/m01_super_admin/presentation/global_banner/global_banner_screen.dart';
import '../../modules/m01_super_admin/presentation/services/services_screen.dart';
import '../../modules/m61_menu_catalogue/presentation/editor/menu_editor_screen.dart';
import '../../shared/catalog/catalog.dart';

/// The hand-made screens, by screen id.
final handMadeScreens = <String, ScreenOverride>{
  // S01-11 Global banner: the super admin adds, edits, deletes, reorders and switches the banners.
  'S01-11': (_, s) => GlobalBannerScreen(s),
  // S61-02 Menu editor: add, edit and take off the items of every outlet.
  'S61-02': (_, s) => MenuEditorScreen(s),
  // S01-16 Services: every spa, pool, museum, shop, venue, table, room and event offering.
  'S01-16': (_, s) => ServicesScreen(s),
};
