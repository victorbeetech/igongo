"use client";
// S01-04 Module health: every module with its real status (on, off, or in
// maintenance), counted from the API. Error counts, response times and queued
// jobs are not recorded by the API yet, so they are not shown here at all: no
// made-up numbers. Switches are changed on the Modules list (S01-02).

import { useModules } from "@/modules/m01-super-admin/data/consoleApi";
import { LiveData } from "@/shared/api/LiveData";
import type { ScreenContext } from "@/shared/catalog/types";
import { PurposeText } from "@/shared/screens/parts/PurposeText";
import { SectionHeader } from "@/shared/ui/section/SectionHeader";

/** The status word for one module: in maintenance, on, or off. */
const statusOf = (m: { enabled: boolean; maintenance: boolean }) => (m.maintenance ? "Maintenance" : m.enabled ? "On" : "Off");

/** The module health page: real status per module, and a count of each status. */
export function ModuleHealthPage({ screen }: { screen: ScreenContext }) {
  const modules = useModules();
  return (
    <>
      <PurposeText text={screen.spec.purpose} />
      <LiveData query={modules} name={screen.spec.name}>
        {(d) => {
          // Step 1: count the real statuses, so the numbers match the list below.
          const on = d.items.filter((m) => m.enabled && !m.maintenance).length;
          const maintenance = d.items.filter((m) => m.maintenance).length;
          const off = d.items.length - on - maintenance;
          return (
            <div className="grid gap-3 pb-4">
              <p className="mx-4 text-caption text-muted">
                {d.items.length} modules: {on} on, {maintenance} in maintenance, {off} off. Error counts, response times and queued jobs are not recorded yet, so they are not shown.
              </p>
              {/* Step 2: an empty list says so, instead of showing rows. */}
              {d.items.length === 0 && <p className="mx-4 text-caption">No modules yet.</p>}
              {[...new Set(d.items.map((m) => m.group))].map((group) => (
                <section key={group}>
                  <SectionHeader title={group} />
                  <div className="mx-4 divide-y divide-line rounded-md border border-line bg-surface">
                    {d.items
                      .filter((m) => m.group === group)
                      .map((m) => (
                        <div key={m.moduleKey} className="flex items-center justify-between gap-3 px-3 py-2">
                          <span>{m.number}. {m.name}</span>
                          <span className="text-caption text-muted">{statusOf(m)}</span>
                        </div>
                      ))}
                  </div>
                </section>
              ))}
            </div>
          );
        }}
      </LiveData>
    </>
  );
}
