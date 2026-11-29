"use client";
// One row of the services list: its name and booking type, a show or hide switch,
// and a two-step delete (Delete, then Confirm) so a service is never removed by one tap.

import { useState } from "react";
import { ugx } from "@/shared/format/ugx";
import { Button } from "@/shared/ui/button/Button";
import { SwitchRow } from "@/shared/ui/switch/SwitchRow";
import type { Service } from "../domain/service";
import { useDeleteService, useEditService } from "../data/servicesApi";

/** One service's row: name, price, show or hide, and delete. */
export function ServiceRow({ service, onOpen }: { service: Service; onOpen: (s: Service) => void }) {
  const edit = useEditService();
  const del = useDeleteService();
  // True once Delete is pressed, until the super admin confirms or cancels.
  const [askingDelete, setAskingDelete] = useState(false);
  return (
    <div className="grid gap-2 border-b border-border py-2">
      <div className="flex flex-wrap items-baseline justify-between gap-2">
        <button type="button" className="text-left font-bold" onClick={() => onOpen(service)}>
          {service.name}
        </button>
        <span className="text-caption text-muted">
          {service.category || "No category"} · {ugx(service.price)}
        </span>
      </div>
      <SwitchRow
        label={service.visibleToClients && service.active ? "Shown to guests" : "Hidden from guests"}
        hint="Hidden services stay in the list here, but guests cannot see or book them."
        on={service.visibleToClients && service.active}
        onChange={(on) => edit.mutate({ id: service.id, patch: { active: on, visibleToClients: on } })}
        disabled={edit.isPending}
      />
      {askingDelete ? (
        <div className="flex flex-wrap gap-2">
          <Button variant="danger" onClick={() => del.mutate(service.id)} disabled={del.isPending}>
            Confirm delete
          </Button>
          <Button variant="secondary" onClick={() => setAskingDelete(false)}>
            Cancel
          </Button>
        </div>
      ) : (
        <div>
          <Button variant="text" onClick={() => setAskingDelete(true)}>
            Delete
          </Button>
        </div>
      )}
    </div>
  );
}
