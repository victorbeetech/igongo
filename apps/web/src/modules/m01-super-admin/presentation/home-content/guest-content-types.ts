// The guest app's content document as the super admin's web pages see it.
// The API checks the shape on save; only the banners are edited on this page.

/** One home banner: the slide in the guest app's hero carousel. */
export type GuestBanner = {
  id: string;
  /** Shown to guests when true. */
  active: boolean;
  sortOrder: number;
  title: string;
  subtitle: string | null;
  /** The picture's https address (an uploaded picture gets one), or null for the placeholder. */
  imageUrl: string | null;
  /** Where a tap goes: an app route such as "/food", an https link, or null for no tap. */
  linkTarget: string | null;
};

/** The whole document. Only `logoUrl` and `banners` are edited here; every other list is kept as it came. */
export type GuestContentDoc = { logoUrl: string | null; banners: GuestBanner[] } & Record<string, unknown>;

/** The most banners the API keeps. */
export const MAX_GUEST_BANNERS = 200;
