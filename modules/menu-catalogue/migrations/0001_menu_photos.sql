CREATE TABLE "menu"."photos" (
	"id" text PRIMARY KEY NOT NULL,
	"owner_kind" text NOT NULL,
	"owner_key" text NOT NULL,
	"sort_order" integer NOT NULL,
	"type" text NOT NULL,
	"key" text NOT NULL,
	"thumbnail" boolean NOT NULL,
	"created_at" timestamp with time zone NOT NULL
);
--> statement-breakpoint
CREATE INDEX "photos_owner_idx" ON "menu"."photos" USING btree ("owner_kind","owner_key","sort_order");--> statement-breakpoint
ALTER TABLE "menu"."items" DROP COLUMN "photo_url";