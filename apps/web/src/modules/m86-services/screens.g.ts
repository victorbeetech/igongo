// Module 86: Services Catalogue. Its one web screen, S86-01, is the super admin's
// list of every bookable service, with add, change, show or hide and delete.
// Written by hand in the same shape the generator writes, and listed in the catalogue
// by catalog.g.ts. The page reads the live API; it has no sample data.

import type { ModuleSpec } from "@/shared/catalog/types";

/** Module 86, Services Catalogue: its screens, with no dialogs and no sample data. */
export const m86Services: ModuleSpec = {
  code: "86",
  name: "Services Catalogue",
  slug: "services",
  screens: [
    {
      id: "S86-01",
      name: "Services catalogue",
      purpose: "Every service the hotel sells: add, change, show or hide, and delete",
      route: "/services/services-catalogue",
      kind: "settings",
      surfaces: ["web"],
      opens: [],
      dialogs: [],
      fields: [],
    },
  ],
  dialogs: [],
  mock: { items: [], statuses: [], kpis: [], fields: [] },
};
