// An outlet that sells food, such as the main restaurant (modules/menu-catalogue).

import type { MenuPhoto } from "./menuPhoto";

export interface Outlet {
  key: string;
  name: string;
  /** Full address of the thumbnail the outlet card shows, or null. */
  photoUrl: string | null;
  /** Every photo of the outlet, in gallery order. */
  photos: MenuPhoto[];
}
