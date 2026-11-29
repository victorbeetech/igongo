-- Random account numbers instead of a counting sequence (0002).
-- A person's number is their ID: 6 to 10 digits, random, never sequential,
-- never starting with 1 by design, and never handed out twice. It is plain
-- digits so it can be written on an NFC staff card.

-- Numbers that were given to an account and then removed stay reserved here,
-- so a deleted account's number is never reissued. Account deletion (a later
-- step) will add a row here before it removes the account.
CREATE TABLE "users_login"."retired_display_number" (
  "number" bigint PRIMARY KEY,
  "retired_at" timestamp with time zone NOT NULL DEFAULT now()
);
--> statement-breakpoint
-- Picks a new number: a random whole number from 100000 to 9999999999 that no
-- account holds now and that is not retired. The random part comes from a
-- UUID (48 random bits), reduced to the 9,900,000,000 values in range.
-- The loop repeats only on the very rare clash.
CREATE FUNCTION "users_login"."new_display_number"() RETURNS bigint
LANGUAGE plpgsql AS $$
DECLARE
  candidate bigint;
BEGIN
  LOOP
    -- Step 1: take 12 hex digits (48 random bits) from a new UUID and read them as a number.
    -- Step 2: reduce them to the range, then move the start up to 100000 (six digits).
    candidate := 100000 + ((('x' || substr(replace(gen_random_uuid()::text, '-', ''), 1, 12))::bit(48)::bigint) % 9900000000);
    -- Step 3: stop once no account and no retired number uses it.
    EXIT WHEN NOT EXISTS (SELECT 1 FROM "users_login"."user" WHERE "display_number" = candidate)
      AND NOT EXISTS (SELECT 1 FROM "users_login"."retired_display_number" WHERE "number" = candidate);
  END LOOP;
  RETURN candidate;
END;
$$;
--> statement-breakpoint
-- The counting sequence goes. Its default goes first, because the column uses it.
ALTER TABLE "users_login"."user" ALTER COLUMN "display_number" DROP DEFAULT;
--> statement-breakpoint
DROP SEQUENCE "users_login"."user_display_number_seq";
--> statement-breakpoint
-- Existing accounts get new random numbers. One account at a time, so every
-- new number is checked against the ones already given out in this run.
DO $$
DECLARE
  r record;
BEGIN
  FOR r IN SELECT "id" FROM "users_login"."user" ORDER BY "created_at", "id" LOOP
    UPDATE "users_login"."user" SET "display_number" = "users_login"."new_display_number"() WHERE "id" = r.id;
  END LOOP;
END;
$$;
--> statement-breakpoint
-- Every new account gets a random number when it is created, whichever sign-up path makes it.
ALTER TABLE "users_login"."user" ALTER COLUMN "display_number" SET DEFAULT "users_login"."new_display_number"();
