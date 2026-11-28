"use client";
// Queries and changes for the Menus pages (S61-01 to S61-04) and the guest's
// food pages (module 62 reads the menu through these too, by address only).

import { useQuery } from "@tanstack/react-query";
import { api } from "@/shared/api/apiClient";
import { useApiMutation } from "@/shared/api/useApiMutation";
import type { MenuItem } from "@/shared/api/types/menuItem";
import type { MenuSettings } from "@/shared/api/types/menuSettings";
import type { Outlet } from "@/shared/api/types/outlet";
import type { ItemGallery } from "@/shared/api/types/itemGallery";
import { base64Of } from "@/shared/files/uploadPhoto";

export const useOutlets = () => useQuery({ queryKey: ["menu", "outlets"], queryFn: () => api<{ items: Outlet[] }>("/api/menu/outlets") });

/** The menu of [outlet] (or all); [all] for staff, with hidden and switched-off items. */
export const useMenuItems = (outlet: string, all = false) =>
  useQuery({ queryKey: ["menu", "items", outlet, all], queryFn: () => api<{ items: MenuItem[] }>(`/api/menu/items?${new URLSearchParams({ ...(outlet ? { outlet } : {}), ...(all ? { all: "1" } : {}) }).toString()}`) });

export const useMenuSettings = () => useQuery({ queryKey: ["menu", "settings"], queryFn: () => api<MenuSettings>("/api/menu/settings") });

/** The outlets to save: key and name only; photos are changed in their own galleries. */
export interface OutletsToSave {
  outlets: { key: string; name: string }[];
  clientOutlets: string[];
}

export const useSaveMenuSettings = () => useApiMutation((s: OutletsToSave) => api<MenuSettings>("/api/menu/settings", { method: "PUT", body: s }), { done: "Outlets saved", refresh: [["menu"]] });

export const useAddItem = () => useApiMutation((i: Partial<MenuItem>) => api<MenuItem>("/api/menu/items", { method: "POST", body: i }), { done: "Item added", refresh: [["menu"]] });

export const useEditItem = () => useApiMutation((v: { id: string; patch: Partial<MenuItem> }) => api<MenuItem>(`/api/menu/items/${v.id}`, { method: "PATCH", body: v.patch }), { done: "Item saved", refresh: [["menu"]] });

export const useSetStock = () => useApiMutation((v: { id: string; inStock: boolean }) => api<MenuItem>(`/api/menu/items/${v.id}/stock`, { method: "POST", body: { inStock: v.inStock } }), { done: "Stock updated", refresh: [["menu"]] });

/** Adds the photos in [files] to the gallery at [base], one after another. Returns the last gallery. */
async function addPhotosInTurn(base: string, files: File[]): Promise<ItemGallery | null> {
  let gallery: ItemGallery | null = null;
  for (const file of files) {
    const data = await base64Of(file);
    gallery = await api<ItemGallery>(`${base}/photos`, { method: "POST", body: { data } });
  }
  return gallery;
}

/**
 * The photo changes of one gallery (a dish or an outlet). [base] is its API
 * path, such as `/api/menu/items/ID` or `/api/menu/outlets/KEY`.
 */
export function usePhotoActions(base: string) {
  return {
    /** Adds photos, one after another. */
    add: useApiMutation((files: File[]) => addPhotosInTurn(base, files), { done: "Photos added", refresh: [["menu"]] }),
    /** Deletes one photo. */
    remove: useApiMutation((photoId: string) => api<ItemGallery>(`${base}/photos/${photoId}`, { method: "DELETE" }), { done: "Photo deleted", refresh: [["menu"]] }),
    /** Makes one photo the card's thumbnail. */
    thumbnail: useApiMutation((photoId: string) => api<ItemGallery>(`${base}/photos/${photoId}/thumbnail`, { method: "POST" }), { done: "Thumbnail changed", refresh: [["menu"]] }),
    /** Saves the order: [photoIds] is every photo of the gallery, in its new order. */
    reorder: useApiMutation((photoIds: string[]) => api<ItemGallery>(`${base}/photos/order`, { method: "PUT", body: { photoIds } }), { done: "Photo order saved", refresh: [["menu"]] }),
  };
}
