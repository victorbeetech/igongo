"use client";
// The Scan tab. Scanning a colleague's card is done by an operator on a station device, so this tab explains it.

import { Card } from "@/shared/ui/card/Card";

/** Scan tab: how scanning works for this card holder. */
export function PortalScan() {
  return (
    <Card>
      <p className="text-label font-bold">Scanning is done at a station</p>
      <p className="mt-1 text-body text-muted">Gate, reception and canteen devices read cards. Hold your card to the device, or show your QR code.</p>
    </Card>
  );
}
