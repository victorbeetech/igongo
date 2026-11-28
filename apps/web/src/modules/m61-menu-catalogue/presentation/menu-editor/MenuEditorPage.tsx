"use client";
// S61-02 Menu editor and S61-03 Item editor: the restaurants (add, rename,
// switch on or off for guests, remove), the meal lists (sections, tags, allergens),
// then the form that adds a meal. Prices are the hotel's, never code.

import { useMenuSettings } from "@/modules/m61-menu-catalogue/data/menuApi";
import { ItemForm } from "@/modules/m61-menu-catalogue/presentation/parts/ItemForm";
import { ItemPhotosCard } from "./ItemPhotosCard";
import { OutletPhotosCard } from "./OutletPhotosCard";
import { MealListsCard } from "@/modules/m61-menu-catalogue/presentation/parts/MealListsCard";
import { LiveData } from "@/shared/api/LiveData";
import type { ScreenContext } from "@/shared/catalog/types";
import { PurposeText } from "@/shared/screens/parts/PurposeText";
import { OutletsManager } from "./OutletsManager";

export function MenuEditorPage({ screen }: { screen: ScreenContext }) {
  const settings = useMenuSettings();
  return (
    <>
      <PurposeText text={screen.spec.purpose} />
      <div className="grid gap-3 p-4">
        <LiveData query={settings} name="Restaurants">
          {(s) => (
            <>
              <OutletsManager settings={s} />
              <MealListsCard settings={s} />
              <ItemForm settings={s} />
              <OutletPhotosCard outlets={s.outlets} />
              <ItemPhotosCard outlets={s.outlets.map((o): [string, string] => [o.key, o.name])} />
            </>
          )}
        </LiveData>
      </div>
    </>
  );
}
