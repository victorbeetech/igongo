"use client";
// Queries and changes for the services catalogue (super admin). Staff see every
// service with `all=1`, hidden ones included.

import { useQuery } from "@tanstack/react-query";
import { api } from "@/shared/api/apiClient";
import { useApiMutation } from "@/shared/api/useApiMutation";
import type { Service } from "../domain/service";

/** The key the services queries share, so a change refreshes them all. */
export const SERVICES_KEY = ["services", "catalog"];

/** Every service, for staff (hidden ones too). */
export const useServices = () => useQuery({ queryKey: [...SERVICES_KEY, "all"], queryFn: () => api<{ items: Service[] }>("/api/services/catalog?all=1") });

/** Adds a service. */
export const useAddService = () => useApiMutation((body: object) => api<Service>("/api/services/catalog", { method: "POST", body }), { done: "Added", refresh: [SERVICES_KEY] });

/** Changes a service, such as hiding it (`active`, `visibleToClients`). */
export const useEditService = () =>
  useApiMutation((v: { id: string; patch: object }) => api<Service>(`/api/services/catalog/${v.id}`, { method: "PATCH", body: v.patch }), { done: "Saved", refresh: [SERVICES_KEY] });

/** Deletes a service for good. */
export const useDeleteService = () =>
  useApiMutation((id: string) => api<{ deleted: boolean }>(`/api/services/catalog/${id}`, { method: "DELETE" }), { done: "Deleted", refresh: [SERVICES_KEY] });
