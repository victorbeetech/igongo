// The bundled hero banners shown on the guest home when the admin has no active
// banners yet. They are the owner's real pictures, shipped inside the app.

import '../../../../../shared/hotel/domain/hotel_content_item.dart';

/// The bundled fallback banners, in the order they should show: the two promotions
/// first, then the four welcome banners.
const guestHeroFallbackBanners = <HotelContentItem>[
  HotelContentItem(
    id: 'fallback-buffet',
    title: 'Daily buffet',
    subtitle: 'All you can eat, UGX 45,000',
    imageFileId: 'assets/photos/owner-promo-buffet.jpg',
    screen: '',
  ),
  HotelContentItem(
    id: 'fallback-pizza',
    title: 'Pizza Wednesday',
    subtitle: 'Buy 1 get 1 free at UGX 38,000',
    imageFileId: 'assets/photos/owner-promo-pizza-wednesday.jpg',
    screen: '',
  ),
  HotelContentItem(
    id: 'fallback-welcome',
    title: 'Welcome to Igongo',
    subtitle: 'The hotel, the longhorn statue and the Erijukiro Museum',
    imageFileId: 'assets/photos/owner-banner-welcome.jpg',
    screen: '',
  ),
  HotelContentItem(
    id: 'fallback-food',
    title: 'Taste of Uganda',
    subtitle: 'Local dishes from the Kaahwa restaurant',
    imageFileId: 'assets/photos/owner-banner-food.jpg',
    screen: '',
  ),
  HotelContentItem(
    id: 'fallback-culture',
    title: 'Living Culture',
    subtitle: 'The cultural village and the Craft Village huts',
    imageFileId: 'assets/photos/owner-banner-culture.jpg',
    screen: '',
  ),
  HotelContentItem(
    id: 'fallback-stay',
    title: 'Stay with us',
    subtitle: 'Rooms with a hill view and a balcony',
    imageFileId: 'assets/photos/owner-banner-stay.jpg',
    screen: '',
  ),
];
