-- Removes the five demo quick actions (Book stay, Dine in, Museum, Spa, Pool)
-- from a saved home section, if the super admin never changed them. The app then
-- shows the resort services on Home instead. Anything the super admin entered
-- is kept: the update only runs when the saved list is exactly the five demo items.
UPDATE "super_admin"."settings"
SET "value" = jsonb_set("value", '{quickActions,items}', '[]'::jsonb),
    "updated_at" = now(),
    "updated_by" = 'migration: clear demo quick actions'
WHERE "section" = 'home'
  AND jsonb_typeof("value"->'quickActions'->'items') = 'array'
  AND jsonb_array_length("value"->'quickActions'->'items') = 5
  AND "value"->'quickActions'->'items'->0->>'title' = 'Book stay'
  AND "value"->'quickActions'->'items'->1->>'title' = 'Dine in'
  AND "value"->'quickActions'->'items'->2->>'title' = 'Museum'
  AND "value"->'quickActions'->'items'->3->>'title' = 'Spa'
  AND "value"->'quickActions'->'items'->4->>'title' = 'Pool';
