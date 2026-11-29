"use client";
// The form for one service: the same fields for adding and changing. The times
// show only for slot services and the date window for every kind. Saves through
// the parent's `onSave`.

import { SelectInput } from "@/shared/ui/field/SelectInput";
import { TextArea } from "@/shared/ui/field/TextArea";
import { TextInput } from "@/shared/ui/field/TextInput";
import { Button } from "@/shared/ui/button/Button";
import type { OfferingKind } from "@/shared/bookings/types/offering";
import type { PayChoice, ServiceDraft } from "../domain/serviceDraft";

/** The words for each booking type on the form. */
const KIND_WORDS: [OfferingKind, string][] = [
  ["nights", "Stay (per night)"],
  ["slot", "Ticket or pass (date and time)"],
  ["stock", "Item in stock"],
  ["enquiry", "Request priced by staff"],
];

/** The words for each pay choice. */
const PAY_WORDS: [PayChoice, string][] = [
  ["both", "Pay now or on arrival"],
  ["now", "Pay now only"],
  ["arrival", "Pay on arrival only"],
];

interface ServiceFormProps {
  /** The values being typed. */
  draft: ServiceDraft;
  /** Called with the new values after each change. */
  onChange: (draft: ServiceDraft) => void;
  /** Called when the Save button is pressed. */
  onSave: () => void;
  /** True while saving, so the button is disabled. */
  saving: boolean;
  /** The button's words, such as "Add" or "Save". */
  saveLabel: string;
}

/** The fields of one service. */
export function ServiceForm({ draft, onChange, onSave, saving, saveLabel }: ServiceFormProps) {
  // Changes one field and keeps the others as they are.
  const set = (field: keyof ServiceDraft) => (value: string) => onChange({ ...draft, [field]: value });
  // A name of at least two letters and a price are needed before Save is enabled.
  const ready = draft.name.trim().length >= 2 && !saving;
  return (
    <div className="grid gap-2">
      <div className="grid gap-2 sm:grid-cols-3">
        <SelectInput label="Booking type" value={draft.kind} onChange={(kind) => onChange({ ...draft, kind: kind as OfferingKind })} options={KIND_WORDS.map(([k, w]) => [k, w])} />
        <TextInput label="Name" value={draft.name} onChange={set("name")} />
        <TextInput label="Category, such as Wellness" value={draft.category} onChange={set("category")} />
        <TextInput label="Price (UGX, includes VAT)" type="number" value={draft.price} onChange={set("price")} />
        <TextInput label={draft.kind === "stock" ? "In stock" : "Places or rooms"} type="number" value={draft.capacity} onChange={set("capacity")} />
        <TextInput label="Icon key, such as spa (optional)" value={draft.iconKey} onChange={set("iconKey")} />
        {draft.kind === "slot" && <TextInput label="Times, such as 09:00, 11:00 (empty: all day)" value={draft.slots} onChange={set("slots")} />}
        {draft.kind === "slot" && <TextInput label="Only on (for an event)" type="date" value={draft.onDate} onChange={set("onDate")} />}
        <TextInput label="First bookable day (optional)" type="date" value={draft.dateFrom} onChange={set("dateFrom")} />
        <TextInput label="Last bookable day (optional)" type="date" value={draft.dateTo} onChange={set("dateTo")} />
        <SelectInput label="How guests pay" value={draft.payChoice} onChange={(p) => onChange({ ...draft, payChoice: p as PayChoice })} options={PAY_WORDS.map(([k, w]) => [k, w])} />
      </div>
      <TextArea label="Description" value={draft.description} onChange={set("description")} rows={2} />
      <TextArea label="Photo links, one per line (the first is the cover)" value={draft.photos} onChange={set("photos")} rows={3} />
      <div className="flex flex-wrap items-center gap-2">
        <label className="flex items-center gap-2 text-body">
          <input type="checkbox" checked={draft.visible} onChange={(e) => onChange({ ...draft, visible: e.target.checked })} />
          Show to guests
        </label>
        <Button onClick={onSave} disabled={!ready}>
          {saving ? "Saving..." : saveLabel}
        </Button>
      </div>
    </div>
  );
}
