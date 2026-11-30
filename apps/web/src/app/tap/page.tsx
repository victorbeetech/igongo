// The card page: the address a staff card's link opens (/tap/?qr=...).
// Built as one static page; the card code is read from the address in the browser.

import type { Metadata } from "next";
import { TapPage } from "@/modules/m16-staff-cards/tap/presentation/TapPage";

/** Not indexed by search engines: each link belongs to one card. */
export const metadata: Metadata = { title: "Igongo staff card", robots: { index: false, follow: false } };

/** Draws the card portal. */
export default function Page() {
  return <TapPage />;
}
