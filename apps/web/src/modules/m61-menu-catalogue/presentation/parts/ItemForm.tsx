"use client";
// Parts shared by the Menus page and the Menu editor: the add-meal form.
// Section, tags and allergens are picked from the super admin's lists, never typed.

import { useState } from "react";
import { useAddItem } from "@/modules/m61-menu-catalogue/data/menuApi";
import { parseOptions } from "@/modules/m61-menu-catalogue/domain/parseOptions";
import type { MenuSettings } from "@/shared/api/types/menuSettings";
import { Button } from "@/shared/ui/button/Button";
import { Card } from "@/shared/ui/card/Card";
import { SelectInput } from "@/shared/ui/field/SelectInput";
import { TextArea } from "@/shared/ui/field/TextArea";
import { TextInput } from "@/shared/ui/field/TextInput";

/** The form that adds one meal to a restaurant. The lists come from the super admin's settings. */
export function ItemForm({ settings }: { settings: MenuSettings }) {
  const add = useAddItem();
  const restaurants: [string, string][] = settings.outlets.map((o) => [o.key, o.name]);
  // Blank values: the first restaurant and section, nothing ticked. Pickers keep their last choice after a save.
  const blank = { outlet: "", section: "", name: "", description: "", price: "", prepMinutes: "15", calories: "", serves: "", compareAtPrice: "", options: "", tags: [] as string[], allergens: [] as string[] };
  const [v, setV] = useState(blank);
  // The drop-downs show the first choice until one is picked, so the save always matches what is on screen.
  const outlet = v.outlet || restaurants[0]?.[0] || "";
  const section = v.section || settings.sections[0] || "";
  // Why the button is off, shown under it so the user knows what to fill in. Empty when it can be saved.
  const missing =
    !outlet ? "Add a restaurant first, on this page." : !section ? "Add a section first, under Meal lists." : v.name.trim().length < 2 ? "Type the meal name (at least 2 letters)." : "";
  // Ticks a box: adds the choice to the list, or takes it out again.
  const toggle = (field: "tags" | "allergens", key: string) =>
    setV({ ...v, [field]: v[field].includes(key) ? v[field].filter((k) => k !== key) : [...v[field], key] });
  const submit = () =>
    add.mutate(
      { outlet, section, name: v.name, description: v.description || null, price: Number(v.price) || 0, prepMinutes: Number(v.prepMinutes) || 0, calories: optionalNumber(v.calories), serves: optionalNumber(v.serves), compareAtPrice: optionalNumber(v.compareAtPrice), options: parseOptions(v.options), tags: v.tags, allergens: v.allergens },
      { onSuccess: () => setV({ ...blank, outlet, section, tags: [], allergens: [] }) },
    );
  return (
    <Card className="grid gap-2">
      <h2 className="text-subtitle font-bold">Add a meal</h2>
      <div className="grid gap-2 sm:grid-cols-3">
        <SelectInput label="Restaurant" value={outlet} onChange={(o) => setV({ ...v, outlet: o })} options={restaurants} />
        <SelectInput label="Section" value={section} onChange={(s) => setV({ ...v, section: s })} options={settings.sections.map((s): [string, string] => [s, s])} />
        <TextInput label="Meal name" value={v.name} onChange={(name) => setV({ ...v, name })} />
        <TextInput label="Price (UGX)" type="number" value={v.price} onChange={(price) => setV({ ...v, price })} />
        <TextInput label="Prep time (minutes)" type="number" value={v.prepMinutes} onChange={(prepMinutes) => setV({ ...v, prepMinutes })} />
        <TextInput label="Calories per portion (optional)" type="number" value={v.calories} onChange={(calories) => setV({ ...v, calories })} />
        <TextInput label="Serves (people, optional)" type="number" value={v.serves} onChange={(serves) => setV({ ...v, serves })} />
        <TextInput label="Was price, UGX (optional)" type="number" value={v.compareAtPrice} onChange={(compareAtPrice) => setV({ ...v, compareAtPrice })} />
      </div>
      <TickBoxes title="Tags" choices={settings.tags} picked={v.tags} onToggle={(k) => toggle("tags", k)} empty="No tags yet. Add them under Meal lists." />
      <TickBoxes title="Allergens" choices={settings.allergens} picked={v.allergens} onToggle={(k) => toggle("allergens", k)} empty="No allergens yet. Add them under Meal lists." />
      <TextArea label="Description (optional)" value={v.description} onChange={(description) => setV({ ...v, description })} rows={2} />
      <TextArea label="Portions and extras (optional). One group per line, e.g. Portion (required): Half kg = 0, 1 kg = 18000" value={v.options} onChange={(options) => setV({ ...v, options })} rows={3} />
      <Button onClick={submit} disabled={add.isPending || missing !== ""}>Add meal</Button>
      {missing && <p className="text-label">{missing}</p>}
    </Card>
  );
}

/** Turns a typed number into a whole number, or null when the box is left blank (the field is optional). */
function optionalNumber(text: string): number | null {
  const n = Number(text);
  return text.trim() === "" || !Number.isFinite(n) ? null : Math.round(n);
}

/** A group of tick boxes: one box per choice in [choices], ticked when it is in [picked]. */
function TickBoxes({ title, choices, picked, onToggle, empty }: { title: string; choices: string[]; picked: string[]; onToggle: (key: string) => void; empty: string }) {
  return (
    <fieldset className="grid gap-1">
      <legend className="text-label">{title}</legend>
      {choices.length === 0 && <p className="text-caption">{empty}</p>}
      <div className="flex flex-wrap gap-3">
        {choices.map((c) => (
          <label key={c} className="flex items-center gap-2 text-body">
            <input type="checkbox" checked={picked.includes(c)} onChange={() => onToggle(c)} />
            {c}
          </label>
        ))}
      </div>
    </fieldset>
  );
}
