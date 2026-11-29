// One photo of a menu item's gallery, as the Menus API returns it (modules/menu-catalogue).

export interface MenuPhoto {
  id: string;
  /** Full address of the photo's picture. */
  url: string;
  /** Its place in the gallery, from 0. */
  sortOrder: number;
  /** True for the one the dish card shows. */
  thumbnail: boolean;
}
