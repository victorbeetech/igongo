-- Copies the demo services of the booking modules into the services catalogue,
-- as ordinary editable, deletable rows. The old modules keep their own rows,
-- so their existing bookings still resolve. Ids are prefixed `demo-<module>-`
-- so they never clash with the rows the super admin adds.
-- Permissions: the super admin manages every service; guests book their own.

-- Rooms (room-bookings): room types.
INSERT INTO "services"."services" ("id","kind","name","description","price","capacity","slots","on_date","photo_url","details","active","visible_to_clients","sort_order","updated_at","category","icon_key","photos","date_from","date_to","pay_options")
SELECT 'demo-rooms-' || o."id", o."kind", o."name", o."description", o."price", o."capacity", o."slots", o."on_date", o."photo_url", o."details", o."active", o."visible_to_clients", o."sort_order", o."updated_at", 'Accommodation', NULL, CASE WHEN o."photo_url" IS NULL THEN '[]'::jsonb ELSE jsonb_build_array(o."photo_url") END, NULL, NULL, '["now","arrival"]'::jsonb
FROM "rooms"."offerings" o
ON CONFLICT ("id") DO NOTHING;
--> statement-breakpoint
-- Museum (museum): tours and tickets.
INSERT INTO "services"."services" ("id","kind","name","description","price","capacity","slots","on_date","photo_url","details","active","visible_to_clients","sort_order","updated_at","category","icon_key","photos","date_from","date_to","pay_options")
SELECT 'demo-museum-' || o."id", o."kind", o."name", o."description", o."price", o."capacity", o."slots", o."on_date", o."photo_url", o."details", o."active", o."visible_to_clients", o."sort_order", o."updated_at", 'Culture', NULL, CASE WHEN o."photo_url" IS NULL THEN '[]'::jsonb ELSE jsonb_build_array(o."photo_url") END, NULL, NULL, '["now","arrival"]'::jsonb
FROM "museum"."offerings" o
ON CONFLICT ("id") DO NOTHING;
--> statement-breakpoint
-- Events & Conferences (events-conferences): halls and gardens.
INSERT INTO "services"."services" ("id","kind","name","description","price","capacity","slots","on_date","photo_url","details","active","visible_to_clients","sort_order","updated_at","category","icon_key","photos","date_from","date_to","pay_options")
SELECT 'demo-events-' || o."id", o."kind", o."name", o."description", o."price", o."capacity", o."slots", o."on_date", o."photo_url", o."details", o."active", o."visible_to_clients", o."sort_order", o."updated_at", 'Events', NULL, CASE WHEN o."photo_url" IS NULL THEN '[]'::jsonb ELSE jsonb_build_array(o."photo_url") END, NULL, NULL, '["now","arrival"]'::jsonb
FROM "events"."offerings" o
ON CONFLICT ("id") DO NOTHING;
--> statement-breakpoint
-- Pool (pool): day passes and loungers.
INSERT INTO "services"."services" ("id","kind","name","description","price","capacity","slots","on_date","photo_url","details","active","visible_to_clients","sort_order","updated_at","category","icon_key","photos","date_from","date_to","pay_options")
SELECT 'demo-pool-' || o."id", o."kind", o."name", o."description", o."price", o."capacity", o."slots", o."on_date", o."photo_url", o."details", o."active", o."visible_to_clients", o."sort_order", o."updated_at", 'Pool', NULL, CASE WHEN o."photo_url" IS NULL THEN '[]'::jsonb ELSE jsonb_build_array(o."photo_url") END, NULL, NULL, '["now","arrival"]'::jsonb
FROM "pool"."offerings" o
ON CONFLICT ("id") DO NOTHING;
--> statement-breakpoint
-- Crafts & Bookshop (crafts-bookshop): products.
INSERT INTO "services"."services" ("id","kind","name","description","price","capacity","slots","on_date","photo_url","details","active","visible_to_clients","sort_order","updated_at","category","icon_key","photos","date_from","date_to","pay_options")
SELECT 'demo-shop-' || o."id", o."kind", o."name", o."description", o."price", o."capacity", o."slots", o."on_date", o."photo_url", o."details", o."active", o."visible_to_clients", o."sort_order", o."updated_at", 'Craft Village', NULL, CASE WHEN o."photo_url" IS NULL THEN '[]'::jsonb ELSE jsonb_build_array(o."photo_url") END, NULL, NULL, '["now","arrival"]'::jsonb
FROM "shop"."offerings" o
ON CONFLICT ("id") DO NOTHING;
--> statement-breakpoint
-- Spa / Humura (spa): treatments.
INSERT INTO "services"."services" ("id","kind","name","description","price","capacity","slots","on_date","photo_url","details","active","visible_to_clients","sort_order","updated_at","category","icon_key","photos","date_from","date_to","pay_options")
SELECT 'demo-spa-' || o."id", o."kind", o."name", o."description", o."price", o."capacity", o."slots", o."on_date", o."photo_url", o."details", o."active", o."visible_to_clients", o."sort_order", o."updated_at", 'Wellness', 'spa', CASE WHEN o."photo_url" IS NULL THEN '[]'::jsonb ELSE jsonb_build_array(o."photo_url") END, NULL, NULL, '["now","arrival"]'::jsonb
FROM "spa"."offerings" o
ON CONFLICT ("id") DO NOTHING;
--> statement-breakpoint
-- Venues & Equipment (venues-equipment): hire items.
INSERT INTO "services"."services" ("id","kind","name","description","price","capacity","slots","on_date","photo_url","details","active","visible_to_clients","sort_order","updated_at","category","icon_key","photos","date_from","date_to","pay_options")
SELECT 'demo-venues-' || o."id", o."kind", o."name", o."description", o."price", o."capacity", o."slots", o."on_date", o."photo_url", o."details", o."active", o."visible_to_clients", o."sort_order", o."updated_at", 'Venues', NULL, CASE WHEN o."photo_url" IS NULL THEN '[]'::jsonb ELSE jsonb_build_array(o."photo_url") END, NULL, NULL, '["now","arrival"]'::jsonb
FROM "venues"."offerings" o
ON CONFLICT ("id") DO NOTHING;
--> statement-breakpoint
-- Tables & dining (tables-dinein): table reservations.
INSERT INTO "services"."services" ("id","kind","name","description","price","capacity","slots","on_date","photo_url","details","active","visible_to_clients","sort_order","updated_at","category","icon_key","photos","date_from","date_to","pay_options")
SELECT 'demo-tables-' || o."id", o."kind", o."name", o."description", o."price", o."capacity", o."slots", o."on_date", o."photo_url", o."details", o."active", o."visible_to_clients", o."sort_order", o."updated_at", 'Dining', NULL, CASE WHEN o."photo_url" IS NULL THEN '[]'::jsonb ELSE jsonb_build_array(o."photo_url") END, NULL, NULL, '["now","arrival"]'::jsonb
FROM "tables"."offerings" o
ON CONFLICT ("id") DO NOTHING;
--> statement-breakpoint
-- The super admin manages every service and every booking; guests book and see their own.
INSERT INTO "roles"."role_permissions" ("role_id","permission_key","scope") SELECT r."id", p.key, 'all' FROM "roles"."roles" r CROSS JOIN (VALUES ('services.offerings.edit'), ('services.bookings.create'), ('services.bookings.view'), ('services.bookings.edit'), ('services.bookings.approve'), ('services.settings.edit')) AS p(key) WHERE r."id" = 'role_super-admin' ON CONFLICT DO NOTHING;
--> statement-breakpoint
INSERT INTO "roles"."role_permissions" ("role_id","permission_key","scope") SELECT r."id", p.key, 'own' FROM "roles"."roles" r CROSS JOIN (VALUES ('services.bookings.create'), ('services.bookings.view')) AS p(key) WHERE r."id" = 'role_guest' ON CONFLICT DO NOTHING;
