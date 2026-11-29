"use client";
// One restaurant on the Menus page: its temporary-closure switch and note, and
// its opening hours for each day of the week. Changes save with the Restaurant
// PATCH endpoint; the server checks the super admin's permission and records it.

import { useState } from "react";
import { useEditOutlet } from "@/modules/m61-menu-catalogue/data/menuApi";
import type { DayHours, Outlet } from "@/shared/api/types/outlet";
import { Button } from "@/shared/ui/button/Button";
import { TextInput } from "@/shared/ui/field/TextInput";
import { SwitchRow } from "@/shared/ui/switch/SwitchRow";

/** Day names in the order the hours are stored (Sunday first, as JavaScript counts days). */
const DAY_NAMES = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];

/** The starting times for a day switched on for the first time. */
const DEFAULT_DAY: DayHours = { open: "07:00", close: "22:00" };

/** The Menus-page row for one restaurant. */
export function OutletHoursRow({ outlet }: { outlet: Outlet }) {
  const edit = useEditOutlet();
  // Step 1: the hours as a draft the super admin edits, one entry per day (null = closed).
  const [days, setDays] = useState<(DayHours | null)[]>(() => outlet.hours ?? DAY_NAMES.map(() => DEFAULT_DAY));
  const [note, setNote] = useState(outlet.closedNote ?? "");
  // Step 2: the hours are "always open" until the super admin turns a day on or off.
  const alwaysOpen = outlet.hours === null;
  // Step 3: switch one day on (with the default times) or off (closed all day).
  const setDay = (i: number, on: boolean) => setDays((d) => d.map((x, n) => (n === i ? (on ? DEFAULT_DAY : null) : x)));
  // Step 4: change one time of an open day.
  const setTime = (i: number, field: keyof DayHours, value: string) => setDays((d) => d.map((x, n) => (n === i && x ? { ...x, [field]: value } : x)));
  return (
    <div className="grid gap-2 border-b border-line py-3 last:border-b-0">
      <h3 className="text-subtitle font-bold">{outlet.name}</h3>
      <SwitchRow
        label={`${outlet.name}: closed for now`}
        hint={outlet.temporarilyClosed ? "Guests see it as closed and cannot order from it." : "Turn on to stop orders straight away, whatever the hours."}
        on={outlet.temporarilyClosed}
        disabled={edit.isPending}
        onChange={(temporarilyClosed) => edit.mutate({ key: outlet.key, patch: { temporarilyClosed } })}
      />
      <div className="grid gap-2 sm:grid-cols-[1fr_auto] sm:items-end">
        <TextInput label="Note shown while closed" hint="For example: Closed for stocktake" value={note} onChange={setNote} />
        <Button variant="secondary" onClick={() => edit.mutate({ key: outlet.key, patch: { closedNote: note.trim() || null } })} disabled={edit.isPending}>
          Save note
        </Button>
      </div>
      <p className="text-caption text-muted">{alwaysOpen ? "No hours set: always open unless closed above." : "Opening hours (hotel time):"}</p>
      {DAY_NAMES.map((day, i) => {
        const d = days[i];
        return (
          <div key={day} className="grid gap-2 sm:grid-cols-[8rem_1fr_1fr] sm:items-end">
            <SwitchRow label={`${day}: open`} on={!!d} disabled={edit.isPending} onChange={(on) => setDay(i, on)} />
            {d && <TextInput label={`${day} opens`} type="time" value={d.open} onChange={(v) => setTime(i, "open", v)} />}
            {d && <TextInput label={`${day} closes`} type="time" value={d.close} onChange={(v) => setTime(i, "close", v)} />}
          </div>
        );
      })}
      <Button onClick={() => edit.mutate({ key: outlet.key, patch: { hours: days } })} disabled={edit.isPending}>
        Save opening hours
      </Button>
    </div>
  );
}
