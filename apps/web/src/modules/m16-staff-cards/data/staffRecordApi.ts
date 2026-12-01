// The HR staff record for one person, for printing their Staff ID card.
// Reads `GET /api/hr/staff/:id`; the API logs the read when someone else looks.

import { useQuery } from "@tanstack/react-query";
import { api } from "@/shared/api/apiClient";

/** The HR fields the card uses (the API sends more; only these are read). */
export interface StaffMemberRecord {
  staffId: string;
  staffNumber: string;
  name: string;
  jobTitle: string | null;
  department: string | null;
  photoUrl: string | null;
  phone: string | null;
  emergencyContact: string | null;
}

/** Loads one staff record; disabled until [staffId] is known. */
export function useStaffRecord(staffId: string | null) {
  return useQuery({
    queryKey: ["hr-staff", "record", staffId],
    enabled: Boolean(staffId),
    queryFn: () => api<StaffMemberRecord>(`/api/hr/staff/${encodeURIComponent(staffId ?? "")}`),
  });
}
