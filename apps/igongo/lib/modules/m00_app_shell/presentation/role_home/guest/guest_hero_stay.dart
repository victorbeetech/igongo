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
      asset: 'assets/photos/owner-promo-buffet.jpg',
      tag: 'Offer',
      eyebrow: 'KAAHWA KANU ZIRE',
      title: 'Daily buffet',
      description: 'All you can eat, UGX 45,000',
      price: 'UGX 45,000',
    ),
    GuestHeroStay(
      asset: 'assets/photos/owner-promo-pizza-wednesday.jpg',
      tag: 'Every Wednesday',
      eyebrow: 'PIZZA',
      title: 'Pizza Wednesday',
      description: 'Buy 1 get 1 free at UGX 38,000',
      price: 'UGX 38,000',
    ),
    GuestHeroStay(
      asset: 'assets/photos/owner-banner-welcome.jpg',
      tag: 'Featured',
      eyebrow: 'WELCOME',
      title: 'Welcome to Igongo',
      description: 'The hotel, the longhorn statue and the Erijukiro Museum',
      price: 'From UGX — / night',
    ),
    GuestHeroStay(
      asset: 'assets/photos/owner-banner-food.jpg',
      tag: 'Food',
      eyebrow: 'FOOD',
      title: 'Taste of Uganda',
      description: 'Local dishes from the Kaahwa restaurant',
      price: 'From UGX — / plate',
    ),
    GuestHeroStay(
      asset: 'assets/photos/owner-banner-culture.jpg',
      tag: 'Culture',
      eyebrow: 'VILLAGE',
      title: 'Living Culture',
      description: 'The cultural village and the Craft Village huts',
      price: 'From UGX — / visit',
    ),
    GuestHeroStay(
      asset: 'assets/photos/owner-banner-stay.jpg',
      tag: 'Stay',
      eyebrow: 'ROOMS',
      title: 'Stay with us',
      description: 'Rooms with a hill view and a balcony',
      price: 'From UGX — / night',
    ),
  ];
}
