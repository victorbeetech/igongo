// The data one Staff ID card prints, built only from the real records: the
// HR staff record (name, role, department, photo, phone, emergency contact)
// and the card record (card number, NFC-linked QR text, issue date). Nothing
// here is sample data. A missing value prints as a dash, never a made-up one.

import type { StaffMemberRecord } from "@/modules/m16-staff-cards/data/staffRecordApi";

/** Where a found card goes back to. Printed on the back; change it here when the hotel's address changes. */
export const RETURN_TO = "Igongo, Biharwe";

/** Everything one card side needs. */
export interface StaffIdCardData {
  name: string;
  role: string;
  department: string;
  staffNumber: string;
  cardNumber: string;
  issuedOn: string;
  phone: string;
  emergencyContact: string;
  photoUrl: string | null;
  /** The QR text that verifies this card (the card's own QR). */
  qr: string;
}

/** Joins the HR record and the card into the printed fields, dashing what is missing. */
export function staffIdCardData(member: StaffMemberRecord, card: { cardNumber: string; qr: string; issuedAt: string | null }): StaffIdCardData {
  return {
    name: member.name,
    role: member.jobTitle ?? "—",
    department: member.department ?? "—",
    staffNumber: member.staffNumber,
    cardNumber: card.cardNumber,
    issuedOn: card.issuedAt ? new Date(card.issuedAt).toLocaleDateString("en-GB", { day: "2-digit", month: "short", year: "numeric" }) : "—",
    phone: member.phone ?? "—",
    emergencyContact: member.emergencyContact ?? "—",
    photoUrl: member.photoUrl ?? null,
    qr: card.qr,
  };
}
