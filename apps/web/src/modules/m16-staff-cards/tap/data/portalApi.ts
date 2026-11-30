"use client";
// Loads the card portal: the holder's public profile and the notices for all
// staff, from the public address `GET /api/portal/card?qr=`. No sign-in needed.

import { useQuery } from "@tanstack/react-query";
import { api } from "@/shared/api/apiClient";

/** The card holder, as the portal shows them. */
export interface PortalHolder {
  name: string;
  staffNumber: string;
  jobTitle: string | null;
  /** The department key, such as `general-management`. */
  department: string | null;
  photoUrl: string | null;
}

/** The card itself. */
export interface PortalCard {
  cardNumber: string;
  status: "unassigned" | "active" | "lost" | "revoked";
}

/** One notice on the board. */
export interface PortalNotice {
  id: string;
  title: string;
  body: string;
  authorName: string;
  pinned: boolean;
  createdAt: string;
}

/** Everything the portal shows, from one call. */
export interface PortalData {
  holder: PortalHolder;
  card: PortalCard;
  notices: PortalNotice[];
}

/** Loads the portal for the card whose QR text is [qr]. Failures are not retried, so a dead link shows at once. */
export const usePortal = (qr: string) =>
  useQuery({
    queryKey: ["portal", qr],
    queryFn: () => api<PortalData>(`/api/portal/card?qr=${encodeURIComponent(qr)}`),
    enabled: qr.length > 0,
    retry: false,
  });
