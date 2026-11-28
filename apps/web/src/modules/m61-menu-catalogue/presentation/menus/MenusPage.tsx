"use client";
// S61-01 Menus and S61-04 Out of stock today: every item by outlet and
// section, with the kitchen's out-of-stock switch (back on by itself the
// next day) and the on-sale switch.

import { useState } from "react";
import { useEditItem, useMenuItems, useMenuSettings, useOutlets, useSetStock } from "@/modules/m61-menu-catalogue/data/menuApi";
import { ItemForm } from "@/modules/m61-menu-catalogue/presentation/parts/ItemForm";
import { MealListsCard } from "@/modules/m61-menu-catalogue/presentation/parts/MealListsCard";
import { OutletSwitches } from "@/modules/m61-menu-catalogue/presentation/parts/OutletSwitches";
import { RestaurantHoursCard } from "@/modules/m61-menu-catalogue/presentation/parts/RestaurantHoursCard";
import { LiveData } from "@/shared/api/LiveData";
import type { ScreenContext } from "@/shared/catalog/types";
import { ugx } from "@/shared/format/ugx";
import { PurposeText } from "@/shared/screens/parts/PurposeText";
import { SelectInput } from "@/shared/ui/field/SelectInput";
import { SwitchRow } from "@/shared/ui/switch/SwitchRow";
import { DataTable } from "@/shared/ui/table/DataTable";

export function MenusPage({ screen }: { screen: ScreenContext }) {
  const outlets = useOutlets();
  const [outlet, setOutlet] = useState("");
  const items = useMenuItems(outlet, true);
  const stock = useSetStock();
  const edit = useEditItem();
  const settings = useMenuSettings();
  return (
    <>
      <PurposeText text={screen.spec.purpose} />
      <div className="grid gap-3 p-4">
        {/* Step 1: which outlets take app orders (they show in the guest Food tab). */}
        <LiveData query={settings} name="Outlets">{(s) => <OutletSwitches settings={s} />}</LiveData>
        <SelectInput label="Restaurant" value={outlet} onChange={setOutlet} options={[["", "Every restaurant"], ...(outlets.data?.items ?? []).map((o): [string, string] => [o.key, o.name])]} />
        <LiveData query={items} name="Menu items">
          {(d) => (
            <DataTable
              rows={d.items}
              rowKey={(i) => i.id}
              empty="No meals yet. Add the first one below."
              columns={[
                { label: "Section", cell: (i) => i.section },
                { label: "Meal", cell: (i) => i.name },
                { label: "Price", cell: (i) => ugx(i.price) },
                { label: "Prep", cell: (i) => `${i.prepMinutes} min` },
                { label: "In stock today", cell: (i) => <SwitchRow label={`${i.name} in stock`} on={i.available || !i.active} disabled={!i.active} onChange={(inStock) => stock.mutate({ id: i.id, inStock })} /> },
                { label: "On sale", cell: (i) => <SwitchRow label={`${i.name} on sale`} on={i.active} onChange={(active) => edit.mutate({ id: i.id, patch: { active } })} /> },
              ]}
            />
          )}
        </LiveData>
        {/* Step 2: each restaurant's opening hours and any temporary closure. */}
        <LiveData query={settings} name="Restaurant hours">{(s) => <RestaurantHoursCard settings={s} />}</LiveData>
        {/* Step 3: the lists meals pick from (sections, tags, allergens). */}
        <LiveData query={settings} name="Meal lists">{(s) => <MealListsCard settings={s} />}</LiveData>
        {/* Step 4: add a meal to any restaurant, right here. */}
        <LiveData query={settings} name="Restaurants">{(s) => <ItemForm settings={s} />}</LiveData>
      </div>
    </>
  );
}
