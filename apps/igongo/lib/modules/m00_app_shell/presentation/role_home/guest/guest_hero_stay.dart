// One featured stay shown on the guest home's hero carousel. The words are demo
// text only; the hotel's real stays replace them later.

/// The words for one hero slide.
class GuestHeroStay {
  /// Creates a stay; every field is shown as written.
  const GuestHeroStay({
    required this.asset,
    required this.tag,
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.price,
  });

  /// The demo picture for this stay, an asset path.
  final String asset;

  /// The small tag at the top left, such as "Featured stay".
  final String tag;

  /// The line above the title, such as "COMING SOON".
  final String eyebrow;

  /// The stay's name.
  final String title;

  /// One line under the title.
  final String description;

  /// The starting price line.
  final String price;

  /// The demo stays the carousel slides through, in order.
  static const demo = <GuestHeroStay>[
    GuestHeroStay(
      asset: 'assets/photos/owner-room.jpg',
      tag: 'Featured stay',
      eyebrow: 'ROOMS',
      title: 'Executive room',
      description: 'A comfortable room with a balcony view',
      price: 'From UGX — / night',
    ),
    GuestHeroStay(
      asset: 'assets/photos/owner-museum-erijukiro.jpg',
      tag: 'Culture',
      eyebrow: 'MUSEUM',
      title: 'Erijukiro Museum',
      description: 'The Ankole longhorn statue and the museum collection',
      price: 'From UGX — / visit',
    ),
    GuestHeroStay(
      asset: 'assets/photos/owner-eclipse-hill.jpg',
      tag: 'Views',
      eyebrow: 'EXPERIENCES',
      title: 'Eclipse Hill',
      description: 'A walk up to the monument with the hills all around',
      price: 'From UGX — / visit',
    ),
  ];
}
