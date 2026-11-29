// One dish or drink on an outlet's menu (module 61), as the app shows it to guests.

import '../../../shared/api/api_client.dart';
import 'menu_photo.dart';
import 'option_group.dart';

/// A menu item.
class MenuItem {
  /// Creates an item.
  const MenuItem({
    required this.id,
    required this.section,
    required this.name,
    required this.price,
    required this.available,
    required this.options,
    required this.allergens,
    this.description,
    this.photoUrl,
    this.photos = const [],
    this.prepMinutes = 0,
    this.tags = const [],
    this.calories,
    this.serves,
    this.compareAtPrice,
  });

  /// Reads one from the API's JSON.
  factory MenuItem.fromJson(Json json) => MenuItem(
    id: '${json['id']}',
    section: '${json['section']}',
    name: '${json['name']}',
    price: (json['price'] as num?)?.toInt() ?? 0,
    available: json['available'] != false,
    options: [for (final g in json['options'] as List<dynamic>? ?? const []) OptionGroup.fromJson(g as Json)],
    allergens: [for (final a in json['allergens'] as List<dynamic>? ?? const []) '$a'],
    description: json['description'] as String?,
    photoUrl: json['photoUrl'] as String?,
    photos: [for (final p in json['photos'] as List<dynamic>? ?? const []) MenuPhoto.fromJson(p as Json)],
    prepMinutes: (json['prepMinutes'] as num?)?.toInt() ?? 0,
    tags: [for (final t in json['tags'] as List<dynamic>? ?? const []) '$t'],
    calories: (json['calories'] as num?)?.toInt(),
    serves: (json['serves'] as num?)?.toInt(),
    compareAtPrice: (json['compareAtPrice'] as num?)?.toInt(),
  );

  /// The item's ID.
  final String id;

  /// Its menu section, such as "Grill".
  final String section;

  /// Its name.
  final String name;

  /// Whole shillings, before options.
  final int price;

  /// False when it is out for today.
  final bool available;

  /// Option groups.
  final List<OptionGroup> options;

  /// Allergens, such as "nuts".
  final List<String> allergens;

  /// More about it.
  final String? description;

  /// True for a takeaway container sold as a menu item (its name has "container").
  /// Containers are offered on takeaway checkout, not shown as dishes.
  bool get isContainer => name.toLowerCase().contains('container');

  /// The dish's thumbnail, the one the dish card shows, or null (the app shows a placeholder).
  final String? photoUrl;

  /// Every photo of the dish, in gallery order (the dish page shows them all).
  final List<MenuPhoto> photos;

  /// The photos the dish page shows, in order: the gallery, or the thumbnail alone when the gallery is empty.
  List<String> get galleryUrls {
    // Step 1: the gallery in its order, when the dish has one.
    final sorted = [...photos]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    if (sorted.isNotEmpty) return [for (final p in sorted) p.url];
    // Step 2: otherwise the thumbnail alone, or nothing (the placeholder shows).
    return [?photoUrl];
  }

  /// Minutes to prepare, from the menu (0 when the restaurant has not set it).
  final int prepMinutes;

  /// Dietary and feature tags from the menu, such as `gluten-free`.
  final List<String> tags;

  /// Kilocalories per portion, or null when the restaurant has not set them.
  final int? calories;

  /// How many people one portion serves, or null when not set.
  final int? serves;

  /// The higher 'was' price in shillings shown struck through, or null for no discount.
  final int? compareAtPrice;
}
