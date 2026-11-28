"use client";
// The dish photo card on the menu editor (S61-03): pick an outlet and a dish,
// then manage its gallery. The item form above it is not changed by this card.

import { useState } from "react";
import { useMenuItems } from "@/modules/m61-menu-catalogue/data/menuApi";
import { LiveData } from "@/shared/api/LiveData";
import { Card } from "@/shared/ui/card/Card";
import { SelectInput } from "@/shared/ui/field/SelectInput";
import { PhotoGallery } from "./PhotoGallery";

/** The outlet and dish pickers, then the chosen dish's gallery. */
export function ItemPhotosCard({ outlets }: { outlets: [string, string][] }) {
  const [outlet, setOutlet] = useState(outlets[0]?.[0] ?? "");
  const [itemId, setItemId] = useState("");
  const items = useMenuItems(outlet, true);
  return (
    <Card className="grid gap-2">
      <h2 className="text-subtitle font-bold">Dish photos</h2>
      <p className="text-caption text-muted">Add several photos of a dish. The thumbnail is the one the dish card shows.</p>
      <SelectInput
        label="Outlet"
        value={outlet}
        onChange={(v) => {
          setOutlet(v);
          setItemId("");
        }}
        options={outlets}
      />
      <LiveData query={items} name="Menu items">
        {(d) => {
          // The chosen dish, if it is still in this outlet's list.
          const item = d.items.find((i) => i.id === itemId);
          return (
            <>
              {d.items.length === 0 ? (
                <p className="text-body text-muted">No items in this outlet yet. Add one above first.</p>
              ) : (
                <SelectInput label="Dish" value={itemId} onChange={setItemId} options={[["", "Choose a dish"], ...d.items.map((i): [string, string] => [i.id, i.name])]} />
              )}
              {item ? <PhotoGallery photosPath={`/api/menu/items/${item.id}/photos`} name={item.name} photos={item.photos} /> : null}
            </>
          );
        }}
      </LiveData>
    </Card>
  );
}
