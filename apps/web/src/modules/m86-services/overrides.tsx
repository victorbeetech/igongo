// The hand-made web pages of module 86 (Services Catalogue). S86-01 is the super
// admin's services list, live from the API.

import type { ScreenOverrides } from "@/shared/catalog/types";
import { ServicesCatalogPage } from "./presentation/ServicesCatalogPage";

/** Module 86's hand-made web pages. */
export const m86Overrides: ScreenOverrides = {
  "S86-01": (screen) => <ServicesCatalogPage screen={screen} />,
};
