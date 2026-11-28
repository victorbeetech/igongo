"use client";
// One restaurant's opening hours and temporary closure, edited on its own and saved
// with the whole menu settings. Each day can be closed, or open between two times.

import { useState } from "react";
import { useSaveMenuSettings } from "@/modules/m61-menu-catalogue/data/menuApi";
import type { DayHours, MenuSettings, OutletSetting } from "@/shared/api/types/menuSettings";
import { Button } from "@/shared/ui/button/Button";
import { TextInput } from "@/shared/ui/field/TextInput";
import { SwitchRow } from "@/shared/ui/switch/SwitchRow";

/** The day names, Monday first, matching the API's day numbers 0 to 6. */
export const DAY_NAMES = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"];

/** True when a day's hours can be saved: closed, or the closing time is after the opening time. */
export const dayIsValid = (d: DayHours) => d.closed || d.open < d.close;

/** One restaurant's hours, temporary closure and guest note, with a save button. [settings] is the whole menu so the save keeps the rest. */
export function OutletHoursEditor({ outlet, settings }: { outlet: OutletSetting; settings: MenuSettings }) {
  const save = useSaveMenuSettings();
  // Step 1: keep the edits in local state until Save is pressed.
  const [hours, setHours] = useState<DayHours[]>(outlet.hours);
  const [closed, setClosed] = useState(outlet.temporarilyClosed);
  const [note, setNote] = useState(outlet.closedNote);
  // Step 2: check every day before saving.
  const allValid = hours.every(dayIsValid);
  // Step 3: change one day in the list.
  const setDay = (day: number, patch: Partial<DayHours>) => setHours(hours.map((h) => (h.day === day ? { ...h, ...patch } : h)));
  // Step 4: save this restaurant inside the whole settings, so nothing else is lost.
  const onSave = () => {
    const outlets = settings.outlets.map((o) => (o.key === outlet.key ? { ...o, hours, temporarilyClosed: closed, closedNote: closed ? note.trim() : "" } : o));
    save.mutate({ ...settings, outlets });
  };
  return (
    <div className="grid gap-3 rounded-md border border-outline p-3">
      <h3 className="text-label font-bold">{outlet.name}</h3>
      <SwitchRow label={`${outlet.name} temporarily closed`} on={closed} disabled={save.isPending} onChange={setClosed} />
      {closed && <TextInput label="Note for guests" hint="Such as Closed for a refit until Monday" value={note} onChange={setNote} />}
      <div className="grid gap-2">
        {hours.map((h) => (
          <div key={h.day} className="grid gap-2 sm:grid-cols-[8rem_1fr_1fr] sm:items-end">
            <SwitchRow label={`${DAY_NAMES[h.day]} open`} on={!h.closed} disabled={save.isPending || closed} onChange={(on) => setDay(h.day, { closed: !on })} />
            <TextInput label={`${DAY_NAMES[h.day]} opens`} type="time" value={h.open} onChange={(open) => setDay(h.day, { open })} />
            <TextInput label={`${DAY_NAMES[h.day]} closes`} type="time" value={h.close} onChange={(close) => setDay(h.day, { close })} />
          </div>
        ))}
      </div>
      {!allValid && <p className="text-caption text-error">A day closes after it opens. Fix the times to save.</p>}
      <Button onClick={onSave} disabled={save.isPending || !allValid}>Save hours for {outlet.name}</Button>
    </div>
  );
}
