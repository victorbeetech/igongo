// One photo of a dish's gallery, as the Menus API returns it (module 61).

/// One photo of a dish.
class MenuPhoto {
  /// Creates a photo.
  const MenuPhoto({required this.id, required this.url, required this.sortOrder, required this.thumbnail});

  /// Reads one photo from the API's JSON.
  factory MenuPhoto.fromJson(Map<String, dynamic> json) => MenuPhoto(
    id: '${json['id']}',
    url: '${json['url']}',
    sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    thumbnail: json['thumbnail'] == true,
  );

  /// The photo's ID.
  final String id;

  /// Its full address (the API's own address plus its path).
  final String url;

  /// Its place in the gallery, from 0.
  final int sortOrder;

  /// True for the photo the dish card shows.
  final bool thumbnail;
}
