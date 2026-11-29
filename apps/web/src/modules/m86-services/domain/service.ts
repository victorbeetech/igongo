// The services catalogue as the web sees it: one service as the API sends it
// (GET /api/services/catalog). Mirrors the API's Service model.

import type { OfferingKind } from "@/shared/bookings/types/offering";

/** How a guest may pay for a service. */
export type PayOption = "now" | "arrival";

/** One bookable service (what the super admin added). */
export interface Service {
  id: string;
  kind: OfferingKind;
  name: string;
  description: string | null;
  category: string;
  iconKey: string | null;
  photos: string[];
  photoUrl: string | null;
  price: number;
  capacity: number;
  slots: string[];
  onDate: string | null;
  dateFrom: string | null;
  dateTo: string | null;
  details: Record<string, string>;
  payOptions: PayOption[];
  active: boolean;
  visibleToClients: boolean;
  sortOrder: number;
}
