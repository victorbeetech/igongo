"use client";
// The outlets card on the Menus page: one "Takes app orders" switch per outlet, and an
// add-outlet form (its key is made from the name). Each change saves the whole menu
// settings; the server checks the permission and records it in the audit trail.

import { useState } from "react";
import { useSaveMenuSettings } from "@/modules/m61-menu-catalogue/data/menuApi";
import type { MenuSettings } from "@/shared/api/types/menuSettings";
import { Button } from "@/shared/ui/button/Button";
import { Card } from "@/shared/ui/card/Card";
import { TextInput } from "@/shared/ui/field/TextInput";
import { SwitchRow } from "@/shared/ui/switch/SwitchRow";

/** Turns a name into an outlet key: lower case, letters and digits, dashes between words. */
export const outletKeyFor = (name: string) => name.trim().toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "");

/** The switches and the add form for the outlets in [settings]. */
export function OutletSwitches({ settings }: { settings: MenuSettings }) {
  const save = useSaveMenuSettings();
  const [name, setName] = useState("");
  // Step 1: switch an outlet's "takes app orders" on or off, keeping the rest of the settings.
  const toggle = (key: string, on: boolean) => {
    const client = on ? [...settings.clientOutlets, key] : settings.clientOutlets.filter((k) => k !== key);
    save.mutate({ ...settings, clientOutlets: [...new Set(client)] });
  };
  // Step 2: add an outlet; a key already in use is refused, so no outlet is overwritten.
  const add = () => {
    const key = outletKeyFor(name);
    if (name.trim().length < 2 || key.length < 2 || settings.outlets.some((o) => o.key === key)) return;
    save.mutate({ ...settings, outlets: [...settings.outlets, { key, name: name.trim() }] }, { onSuccess: () => setName("") });
  };
  return (
    <Card className="grid gap-2">
      <h2 className="text-subtitle font-bold">Takes app orders</h2>
      {settings.outlets.length === 0 && <p className="text-caption">No restaurant yet. Add one below, then switch on &ldquo;takes app orders&rdquo;.</p>}
      {settings.outlets.map((o) => (
        <SwitchRow key={o.key} label={`${o.name}: takes app orders`} on={settings.clientOutlets.includes(o.key)} disabled={save.isPending} onChange={(on) => toggle(o.key, on)} />
      ))}
      <div className="grid gap-2 sm:grid-cols-[1fr_auto] sm:items-end">
        <TextInput label="New restaurant name" value={name} onChange={setName} />
        <Button onClick={add} disabled={save.isPending || name.trim().length < 2}>Add restaurant</Button>
      </div>
    </Card>
  );
}
