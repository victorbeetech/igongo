// The form values for one service while the super admin types them. Numbers and
// lists stay as text until they are sent, so the boxes never fight the typing.
// Converts both ways: a service into form values, and form values into the body
// the API takes.

import type { OfferingKind } from "@/shared/bookings/types/offering";
import type { PayOption, Service } from "./service";

/** The pay choice as one box: both ways, pay now only, or pay on arrival only. */
export type PayChoice = "both" | "now" | "arrival";

/** What the service form holds while it is being typed. */
export interface ServiceDraft {
  kind: OfferingKind;
  name: string;
  description: string;
  category: string;
  iconKey: string;
  /** One photo link per line; the first line is the cover. */
  photos: string;
  price: string;
  capacity: string;
  /** Times of day separated by commas, such as `09:00, 11:00`. */
  slots: string;
  onDate: string;
  dateFrom: string;
  dateTo: string;
  payChoice: PayChoice;
  visible: boolean;
}

/** An empty form for a new service of [kind]. */
export function blankServiceDraft(kind: OfferingKind): ServiceDraft {
  return { kind, name: "", description: "", category: "", iconKey: "", photos: "", price: "", capacity: "", slots: "", onDate: "", dateFrom: "", dateTo: "", payChoice: "both", visible: true };
}

/** The form values of an existing service, ready to change. */
export function serviceDraftOf(s: Service): ServiceDraft {
  return {
    kind: s.kind,
    name: s.name,
    description: s.description ?? "",
    category: s.category,
    iconKey: s.iconKey ?? "",
    photos: s.photos.join("\n"),
    price: String(s.price),
    capacity: String(s.capacity),
    slots: s.slots.join(", "),
    onDate: s.onDate ?? "",
    dateFrom: s.dateFrom ?? "",
    dateTo: s.dateTo ?? "",
    payChoice: payChoiceOf(s.payOptions),
    visible: s.visibleToClients,
  };
}

/** The pay choice box for the pay options a service has. */
function payChoiceOf(options: PayOption[]): PayChoice {
  if (options.length === 1) return options[0] === "now" ? "now" : "arrival";
  return "both";
}

/** The pay options a pay choice means. */
function payOptionsOf(choice: PayChoice): PayOption[] {
  if (choice === "now") return ["now"];
  if (choice === "arrival") return ["arrival"];
  return ["now", "arrival"];
}

/**
 * The body the API takes. Blank text becomes null, numbers are read as numbers,
 * the times and photo lines are split and empty ones dropped.
 */
export function serviceBodyOf(d: ServiceDraft) {
  const photos = d.photos
    .split("\n")
    .map((p) => p.trim())
    .filter(Boolean);
  return {
    kind: d.kind,
    name: d.name,
    description: d.description || null,
    category: d.category,
    iconKey: d.iconKey.trim() || null,
    photos,
    price: Number(d.price) || 0,
    capacity: Number(d.capacity) || 0,
    slots: d.slots
      .split(",")
      .map((t) => t.trim())
      .filter(Boolean),
    onDate: d.onDate || null,
    dateFrom: d.dateFrom || null,
    dateTo: d.dateTo || null,
    payOptions: payOptionsOf(d.payChoice),
    visibleToClients: d.visible,
  };
}
