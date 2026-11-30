/**
 * The card portal: `GET /api/portal/card?qr=`. Public and read-only. It is the
 * address a staff card's link opens, so the holder's portal can load with no
 * sign-in. It returns only the holder's public profile and the notices for all
 * staff. Revoking the link is done in the super admin: reset or report the
 * card lost, and the link stops returning a profile.
 */

import { AppError } from "@igongo/core";
import type { Hono } from "hono";
import type { ApiEnv } from "../../shell/api-env";

export function mountPortalRoute(app: Hono<ApiEnv>) {
  app.get("/api/portal/card", async (c) => {
    const s = c.var.services;
    const staff = s.staffModules();
    // Step 1: the card must be in use, and its holder an active staff member.
    const qr = c.req.query("qr") ?? "";
    const card = qr ? await staff.cardResolver().resolve({ qr }) : null;
    if (!card || card.status !== "active" || !card.staffId) throw new AppError("not_found", "This card is not in use. Ask HR.");
    const holder = await staff.staff().byId(card.staffId);
    if (!holder || holder.status !== "active") throw new AppError("not_found", "This card is not in use. Ask HR.");
    // Step 2: the notices for all staff, pinned first, without author IDs.
    const notices = (await staff.notices(s.changeContext(c.var.actor)).notices.list({ userId: "", roleKeys: [], isStaff: true }, 20, 0)).filter((n) => !n.removedAt);
    // Step 3: return only the public fields.
    return c.json({
      holder: { name: holder.name, staffNumber: holder.staffNumber, jobTitle: holder.jobTitle, department: holder.department, photoUrl: holder.photoUrl },
      card: { cardNumber: card.cardNumber, status: card.status },
      notices: notices.map((n) => ({ id: n.id, title: n.title, body: n.body, authorName: n.authorName, pinned: n.pinned, createdAt: n.createdAt })),
    });
  });
}
