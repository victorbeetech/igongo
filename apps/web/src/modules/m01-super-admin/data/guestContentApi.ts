"use client";
// The guest app's content document (its home banners and the other lists the guest sees),
// read and saved as one whole document by the super admin. Guests read the same document.

import { useQuery } from "@tanstack/react-query";
import { api } from "@/shared/api/apiClient";
import { useApiMutation } from "@/shared/api/useApiMutation";
import type { GuestContentDoc } from "@/modules/m01-super-admin/presentation/home-content/guest-content-types";

/** The whole guest content document, every list and switch, for the super admin. */
export const useGuestContentDoc = () => useQuery({ queryKey: ["guest-content"], queryFn: () => api<GuestContentDoc>("/api/content/all") });

/** Saves the whole document. The other lists come back unchanged, so only the edited list changes. */
export const useSaveGuestContent = () =>
  useApiMutation((doc: GuestContentDoc) => api<GuestContentDoc>("/api/content", { method: "PUT", body: doc }), { done: "Home banners saved", refresh: [["guest-content"]] });
