// Pure edits on the banners list of the content document, as the super admin
// screen makes them: add or replace, delete, and move up or down. Each edit
// keeps sort orders as 0, 1, 2 so the guest app shows them in the set order.
// Works on the raw JSON map so no other list in the document is lost on save.

import '../../api/api_client.dart';

/// Gives every banner its position as its sort order (0 first).
List<Json> _renumbered(List<Json> banners) => [
  for (var i = 0; i < banners.length; i++) {...banners[i], 'sortOrder': i},
];

/// [banners] with the one at [from] moved to [to] (both positions in the list).
List<Json> movedBanner(List<Json> banners, int from, int to) {
  // Step 1: out of range or no move: nothing changes.
  if (from == to || from < 0 || to < 0 || from >= banners.length || to >= banners.length) return banners;
  // Step 2: take the banner out, put it back at the new place, then renumber.
  final list = [...banners];
  final moved = list.removeAt(from);
  list.insert(to, moved);
  return _renumbered(list);
}

/// [banners] with [banner] added at the end, or replacing the banner with the same id.
List<Json> savedBanner(List<Json> banners, Json banner) {
  // Step 1: a banner with this id already exists: replace it in place.
  final index = banners.indexWhere((b) => b['id'] == banner['id']);
  if (index >= 0) {
    final list = [...banners]..[index] = banner;
    return _renumbered(list);
  }
  // Step 2: a new banner goes to the end of the list.
  return _renumbered([...banners, banner]);
}

/// [banners] without the banner with [id].
List<Json> withoutBanner(List<Json> banners, String id) => _renumbered([
  for (final b in banners)
    if (b['id'] != id) b,
]);

/// A new, empty banner, switched on, with a unique id made from the current time.
Json newBanner(DateTime now, {required int sortOrder}) => {
  'id': 'banner-${now.microsecondsSinceEpoch}',
  'active': true,
  'sortOrder': sortOrder,
  'title': '',
  'subtitle': null,
  'imageUrl': null,
  'linkTarget': null,
};
