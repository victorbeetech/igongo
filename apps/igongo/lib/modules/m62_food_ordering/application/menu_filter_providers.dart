// The Food tab's two menu filters: the search text the guest types, and the
// section chip they tap. They only narrow what is shown; they are not saved and
// are not part of any order.

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the text typed in the Food tab's search box (empty shows every dish).
class MenuSearch extends Notifier<String> {
  @override
  String build() => '';

  /// Sets the search text to [text].
  void set(String text) => state = text;
}

/// The Food tab's search text.
final menuSearchProvider = NotifierProvider<MenuSearch, String>(MenuSearch.new);

/// Holds the menu section chosen in the Food tab's chips (null shows every section).
class MenuCategory extends Notifier<String?> {
  @override
  String? build() => null;

  /// Chooses [section]; null means all.
  void set(String? section) => state = section;
}

/// The Food tab's chosen section.
final menuCategoryProvider = NotifierProvider<MenuCategory, String?>(MenuCategory.new);
