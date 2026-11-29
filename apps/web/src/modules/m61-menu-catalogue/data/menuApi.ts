"use client";
// Queries and changes for the Menus pages (S61-01 to S61-04) and the guest's
// food pages (module 62 reads the menu through these too, by address only).

import { useQuery } from "@tanstack/react-query";
import { api } from "@/shared/api/apiClient";
import { useApiMutation } from "@/shared/api/useApiMutation";
import type { MenuItem } from "@/shared/api/types/menuItem";
import type { MenuSettings } from "@/shared/api/types/menuSettings";
import type { DayHours, Outlet } from "@/shared/api/types/outlet";

/** What the super admin may change on one restaurant (only the fields sent change). */
export interface OutletPatch {
  name?: string;
  clientVisible?: boolean;
  hours?: (DayHours | null)[] | null;
  temporarilyClosed?: boolean;
  closedNote?: string | null;
  description?: string | null;
}
import type { ItemGallery } from "@/shared/api/types/itemGallery";
import { base64Of } from "@/shared/files/uploadPhoto";

export const useOutlets = () => useQuery({ queryKey: ["menu", "outlets"], queryFn: () => api<{ items: Outlet[] }>("/api/menu/outlets") });

/** The menu of [outlet] (or all); [all] for staff, with hidden and switched-off items. */
export const useMenuItems = (outlet: string, all = false) =>
  useQuery({ queryKey: ["menu", "items", outlet, all], queryFn: () => api<{ items: MenuItem[] }>(`/api/menu/items?${new URLSearchParams({ ...(outlet ? { outlet } : {}), ...(all ? { all: "1" } : {}) }).toString()}`) });

export const useMenuSettings = () => useQuery({ queryKey: ["menu", "settings"], queryFn: () => api<MenuSettings>("/api/menu/settings") });
/** The settings saved in full: the restaurants, the guest switches and the meal lists. Photos are changed in their own galleries. */
export interface OutletsToSave {
  outlets: { key: string; name: string }[];
  clientOutlets: string[];
  sections: string[];
  tags: string[];
  allergens: string[];
}

export const useSaveMenuSettings = () => useApiMutation((s: OutletsToSave) => api<MenuSettings>("/api/menu/settings", { method: "PUT", body: s }), { done: "Restaurants saved", refresh: [["menu"]] });

/** Adds a venue (super admin only). The key is made from the name by the API. */
export const useAddOutlet = () => useApiMutation((v: { name: string; clientVisible: boolean }) => api<Outlet>("/api/menu/outlets", { method: "POST", body: v }), { done: "Restaurant added", refresh: [["menu"]] });

/** Renames a venue or switches it on or off for guests (super admin only). */
export const useEditOutlet = () => useApiMutation((v: { key: string; patch: OutletPatch }) => api<Outlet>(`/api/menu/outlets/${v.key}`, { method: "PATCH", body: v.patch }), { done: "Restaurant saved", refresh: [["menu"]] });

/** Removes a venue that has no dishes (super admin only). */
export const useRemoveOutlet = () => useApiMutation((key: string) => api<{ key: string }>(`/api/menu/outlets/${key}`, { method: "DELETE" }), { done: "Restaurant removed", refresh: [["menu"]] });

export const useAddItem = () => useApiMutation((i: Partial<MenuItem>) => api<MenuItem>("/api/menu/items", { method: "POST", body: i }), { done: "Meal added", refresh: [["menu"]] });

export const useEditItem = () => useApiMutation((v: { id: string; patch: Partial<MenuItem> }) => api<MenuItem>(`/api/menu/items/${v.id}`, { method: "PATCH", body: v.patch }), { done: "Meal saved", refresh: [["menu"]] });

export const useSetStock = () => useApiMutation((v: { id: string; inStock: boolean }) => api<MenuItem>(`/api/menu/items/${v.id}/stock`, { method: "POST", body: { inStock: v.inStock } }), { done: "Stock updated", refresh: [["menu"]] });

/** Adds the photos in [files] to the gallery at [photosPath], one after another. Returns the last gallery. */
async function addPhotosInTurn(photosPath: string, files: File[]): Promise<ItemGallery | null> {
  let gallery: ItemGallery | null = null;
  for (const file of files) {
    const data = await base64Of(file);
    gallery = await api<ItemGallery>(photosPath, { method: "POST", body: { data } });
  }
  return gallery;
}

/**
 * The photo changes of one gallery (a dish or an outlet). [photosPath] is the
 * gallery's photos address, the menu route for its owner followed by /photos.
 */
export function usePhotoActions(photosPath: string) {
  return {
    /** Adds photos, one after another. */
    add: useApiMutation((files: File[]) => addPhotosInTurn(photosPath, files), { done: "Photos added", refresh: [["menu"]] }),
    /** Deletes one photo. */
    remove: useApiMutation((photoId: string) => api<ItemGallery>(`${photosPath}/${photoId}`, { method: "DELETE" }), { done: "Photo deleted", refresh: [["menu"]] }),
    /** Makes one photo the card's thumbnail. */
    thumbnail: useApiMutation((photoId: string) => api<ItemGallery>(`${photosPath}/${photoId}/thumbnail`, { method: "POST" }), { done: "Thumbnail changed", refresh: [["menu"]] }),
    /** Saves the order: [photoIds] is every photo of the gallery, in its new order. */
    reorder: useApiMutation((photoIds: string[]) => api<ItemGallery>(`${photosPath}/order`, { method: "PUT", body: { photoIds } }), { done: "Photo order saved", refresh: [["menu"]] }),
  };
}
