"use client";
// The super admin's services catalogue (S86-01): every service with its show or
// hide switch and delete, a form to add a new one, and a form to change one that
// is opened from the list. Everything is live from the API; nothing is sample data.

import { useState } from "react";
import { LiveData } from "@/shared/api/LiveData";
import type { ScreenContext } from "@/shared/catalog/types";
import { PurposeText } from "@/shared/screens/parts/PurposeText";
import { Card } from "@/shared/ui/card/Card";
import { SectionHeader } from "@/shared/ui/section/SectionHeader";
import { useAddService, useEditService, useServices } from "../data/servicesApi";
import type { Service } from "../domain/service";
import { blankServiceDraft, serviceBodyOf, serviceDraftOf, type ServiceDraft } from "../domain/serviceDraft";
import { ServiceForm } from "./ServiceForm";
import { ServiceRow } from "./ServiceRow";

/** The services page: the list, then the add form, and the change form when a service is open. */
export function ServicesCatalogPage({ screen }: { screen: ScreenContext }) {
  const services = useServices();
  const add = useAddService();
  const edit = useEditService();
  // The service whose change form is open, or null for the add form only.
  const [open, setOpen] = useState<Service | null>(null);
  // The add form's values, cleared after each successful add.
  const [addDraft, setAddDraft] = useState<ServiceDraft>(() => blankServiceDraft("slot"));
  // The change form's values, reset each time a service is opened.
  const [editDraft, setEditDraft] = useState<ServiceDraft | null>(null);

  // Opens a service for changing, with its values in the form.
  const openService = (s: Service) => {
    setOpen(s);
    setEditDraft(serviceDraftOf(s));
  };

  return (
    <>
      <PurposeText text={screen.spec.purpose} />
      <div className="grid gap-3 p-4">
        <SectionHeader title="Services" />
        <LiveData query={services} name="Services">
          {(list) =>
            list.items.length === 0 ? (
              <Card>
                <p className="text-body">No services yet. Add the first one below.</p>
              </Card>
            ) : (
              <Card className="grid gap-0">
                {list.items.map((s) => (
                  <ServiceRow key={s.id} service={s} onOpen={openService} />
                ))}
              </Card>
            )
          }
        </LiveData>

        {open && editDraft && (
          <Card className="grid gap-2">
            <h3 className="text-subtitle font-bold">Change {open.name}</h3>
            <ServiceForm
              draft={editDraft}
              onChange={setEditDraft}
              saving={edit.isPending}
              saveLabel="Save"
              onSave={() => edit.mutate({ id: open.id, patch: serviceBodyOf(editDraft) }, { onSuccess: () => setOpen(null) })}
            />
          </Card>
        )}

        <Card className="grid gap-2">
          <h3 className="text-subtitle font-bold">Add a service</h3>
          <ServiceForm
            draft={addDraft}
            onChange={setAddDraft}
            saving={add.isPending}
            saveLabel="Add"
            onSave={() => add.mutate(serviceBodyOf(addDraft), { onSuccess: () => setAddDraft(blankServiceDraft(addDraft.kind)) })}
          />
        </Card>
      </div>
    </>
  );
}
