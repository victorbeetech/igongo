"use client";
// The restaurant photo card on the menu editor: pick an outlet, then manage its
// gallery. The thumbnail is the one the outlet card in the guest app shows.

import { useState } from "react";
import { Card } from "@/shared/ui/card/Card";
import { SelectInput } from "@/shared/ui/field/SelectInput";
import type { Outlet } from "@/shared/api/types/outlet";
import { PhotoGallery } from "./PhotoGallery";

/** The outlet picker, then the chosen outlet's gallery. */
export function OutletPhotosCard({ outlets }: { outlets: Outlet[] }) {
  const [key, setKey] = useState(outlets[0]?.key ?? "");
  // The chosen outlet, if it is still in the list.
  const outlet = outlets.find((o) => o.key === key);
  return (
    <Card className="grid gap-2">
      <h2 className="text-subtitle font-bold">Restaurant photos</h2>
      <p className="text-caption text-muted">Add several photos of each restaurant. The thumbnail is the one its card shows.</p>
      {outlets.length === 0 ? (
        <p className="text-body text-muted">Add an outlet above first.</p>
      ) : (
        <>
          <SelectInput label="Restaurant" value={key} onChange={setKey} options={outlets.map((o): [string, string] => [o.key, o.name])} />
          {outlet ? <PhotoGallery photosPath={`/api/menu/outlets/${outlet.key}/photos`} name={outlet.name} photos={outlet.photos} /> : null}
        </>
      )}
    </Card>
  );
}
