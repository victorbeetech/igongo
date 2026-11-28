"use client";
// The Menus card where the super admin sets each restaurant's opening hours and any
// temporary closure. Guests see "Closed" and the note in the Food tab.

import type { MenuSettings } from "@/shared/api/types/menuSettings";
import { Card } from "@/shared/ui/card/Card";
import { OutletHoursEditor } from "@/modules/m61-menu-catalogue/presentation/parts/OutletHoursEditor";

/** The hours card: one editor per restaurant, or a line saying there are none yet. */
export function RestaurantHoursCard({ settings }: { settings: MenuSettings }) {
  return (
    <Card className="grid gap-3">
      <h2 className="text-subtitle font-bold">Restaurant hours</h2>
      <p className="text-caption">Guests can order only while a restaurant is open. Set its days and times, or close it for now with a note.</p>
      {settings.outlets.length === 0 && <p className="text-caption">No restaurant yet. Add one under Takes app orders.</p>}
      {settings.outlets.map((o) => (
        // One editor per restaurant, keyed by its fixed key so each keeps its own edits.
        <OutletHoursEditor key={o.key} outlet={o} settings={settings} />
      ))}
    </Card>
  );
}
