"use client";
// The Menus page card that lists every restaurant's opening hours and temporary
// closure. Each restaurant is one OutletHoursRow.

import type { Outlet } from "@/shared/api/types/outlet";
import { Card } from "@/shared/ui/card/Card";
import { OutletHoursRow } from "./OutletHoursRow";

/** The card. Shows a plain line when there are no restaurants yet. */
export function OutletHoursCard({ outlets }: { outlets: Outlet[] }) {
  return (
    <Card className="grid gap-2">
      <h2 className="text-subtitle font-bold">Opening hours and closures</h2>
      {outlets.length === 0 && <p className="text-caption">Add a restaurant above to set its hours.</p>}
      {outlets.map((o) => (
        <OutletHoursRow key={o.key} outlet={o} />
      ))}
    </Card>
  );
}
