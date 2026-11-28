"use client";
// The super admin's fixed lists for meals: sections, tags and allergens.
// The meal form picks from these lists, so nobody types them in again.

import { useState } from "react";
import { useSaveMenuSettings } from "@/modules/m61-menu-catalogue/data/menuApi";
import type { MenuSettings } from "@/shared/api/types/menuSettings";
import { Button } from "@/shared/ui/button/Button";
import { Card } from "@/shared/ui/card/Card";
import { TextInput } from "@/shared/ui/field/TextInput";

/** The three lists on one card. Each list saves the whole settings with its own change. */
export function MealListsCard({ settings }: { settings: MenuSettings }) {
  return (
    <Card className="grid gap-4">
      <h2 className="text-subtitle font-bold">Meal lists</h2>
      <p className="text-caption">The meal form picks from these lists. Add to them here.</p>
      <ListEditor title="Sections" hint="Such as Grills or Desserts" words="section" items={settings.sections} onChange={(sections) => ({ ...settings, sections })} />
      <ListEditor title="Tags" hint="Such as Vegetarian or Spicy" words="tag" asKey items={settings.tags} onChange={(tags) => ({ ...settings, tags })} />
      <ListEditor title="Allergens" hint="Such as Nuts or Dairy" words="allergen" asKey items={settings.allergens} onChange={(allergens) => ({ ...settings, allergens })} />
    </Card>
  );
}

/** Turns typed words into a key the API accepts: lower case, numbers and dashes, such as "Gluten free" -> "gluten-free". */
const toKey = (words: string) => words.toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "");

/** One list: its items as removable chips, and a box to add one more. [onChange] returns the whole settings to save. [asKey]: the items are keys (tags and allergens), so typed words become keys. */
function ListEditor({ title, hint, words, asKey = false, items, onChange }: { title: string; hint: string; words: string; asKey?: boolean; items: string[]; onChange: (items: string[]) => MenuSettings }) {
  const save = useSaveMenuSettings();
  const [name, setName] = useState("");
  const trimmed = name.trim();
  // The value saved: the typed name, or its key for tags and allergens.
  const value = asKey ? toKey(trimmed) : trimmed;
  // A name is new when no item already has it, ignoring capitals.
  const isNew = !items.some((i) => i.toLowerCase() === value.toLowerCase());
  // Adds the typed name, then clears the box once it has saved.
  const add = () => save.mutate(onChange([...items, value]), { onSuccess: () => setName("") });
  return (
    <div className="grid gap-2">
      <h3 className="text-label font-bold">{title}</h3>
      {items.length === 0 && <p className="text-caption">No {words}s yet. {hint}.</p>}
      <div className="flex flex-wrap gap-2">
        {items.map((item) => (
          // Removing a chip saves the list without it.
          <Button key={item} variant="secondary" disabled={save.isPending} onClick={() => save.mutate(onChange(items.filter((i) => i !== item)))}>
            {item} &times; remove
          </Button>
        ))}
      </div>
      <div className="grid gap-2 sm:grid-cols-[1fr_auto] sm:items-end">
        <TextInput label={`New ${words}`} value={name} onChange={setName} />
        <Button onClick={add} disabled={save.isPending || value.length < 2 || !isNew}>Add {words}</Button>
      </div>
    </div>
  );
}
