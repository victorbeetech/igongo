"use client";
// The staff profile form, shared by Add staff (S22-03) and the edit part of
// Staff profile (S22-02). Empty boxes are sent as "not known" (null).
//
// To link a person who already has the app, HR types the ID shown on that
// person's Me profile (6 to 10 digits). The form looks the person up at once,
// shows who they are. The name and email left empty are filled in from that
// account when the staff member is saved, so nothing is typed twice.

import { useState, type FormEvent } from "react";
import { isAccountNumber, useAccountByNumber, type StaffDraft, type StaffMember } from "@/modules/m22-hr-records/data/staffApi";
import { Button } from "@/shared/ui/button/Button";
import { TextInput } from "@/shared/ui/field/TextInput";

/** The text fields, in form order, with their labels. The person's ID comes first. */
const FIELDS: [keyof StaffDraft, string, string?][] = [
  ["accountNumber", "Person's ID (6 to 10 digits, from their Me profile)"],
  ["name", "Full name"],
  ["department", "Department (such as kitchen)"],
  ["jobTitle", "Job title"],
  ["phone", "Phone", "tel"],
  ["email", "Work email", "email"],
  ["hireDate", "First working day", "date"],
  ["emergencyContact", "Emergency contact"],
];

/** The form; [onSave] gets only filled fields, empty ones as null (the ID is left out when empty). */
export function StaffForm({ initial, onSave, busy, action }: { initial?: StaffMember; onSave: (d: StaffDraft) => void; busy: boolean; action: string }) {
  const [values, setValues] = useState<Record<string, string>>(() => Object.fromEntries(FIELDS.map(([k]) => [k, String(initial?.[k as keyof StaffMember] ?? "")])));
  const number = (values["accountNumber"] ?? "").trim();
  // Step 1: look the person up as soon as the whole ID is typed.
  const found = useAccountByNumber(number);
  const account = found.data;

  function submit(event: FormEvent) {
    event.preventDefault();
    // Turn "" into null so the API clears the field; the ID is sent only when typed.
    const draft = Object.fromEntries(FIELDS.filter(([k]) => k !== "accountNumber").map(([k]) => [k, values[k]?.trim() ? values[k]!.trim() : null])) as StaffDraft;
    onSave(number ? { ...draft, accountNumber: number } : draft);
  }
  // Step 2: say what the ID found, or why it found nothing.
  const status = !number ? null : !isAccountNumber(number) ? "An ID is 6 to 10 digits." : found.isPending ? "Looking…" : found.isError ? "No one has this ID. Ask the person to read it from their Me profile." : null;
  return (
    <form onSubmit={submit} className="grid max-w-lg gap-3">
      {FIELDS.map(([key, label, type]) => (
        <div key={key} className="grid gap-1">
          <TextInput label={label} type={type ?? "text"} value={values[key] ?? ""} onChange={(v) => setValues({ ...values, [key]: v })} required={key === "name" && !number} />
          {key === "accountNumber" && account && <p className="text-sm">Found: {account.name} ({account.email}), {account.kind === "staff" ? "already staff" : "guest account"}. Name and email you leave empty are taken from this account.</p>}
          {key === "accountNumber" && status && <p className="text-sm text-muted">{status}</p>}
        </div>
      ))}
      <Button type="submit" disabled={busy || (!!number && !account)}>{busy ? "Saving…" : action}</Button>
    </form>
  );
}
