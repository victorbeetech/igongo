CREATE SCHEMA "services";
--> statement-breakpoint
CREATE TABLE "services"."bookings" (
	"id" text PRIMARY KEY NOT NULL,
	"code" text NOT NULL,
	"offering_id" text NOT NULL,
	"offering_name" text NOT NULL,
	"kind" text NOT NULL,
	"user_id" text,
	"guest_name" text NOT NULL,
	"guest_phone" text,
	"date" text,
	"end_date" text,
	"slot" text,
	"unit" text,
	"gate_code" text,
	"units" integer NOT NULL,
	"total" integer NOT NULL,
	"paid" integer NOT NULL,
	"status" text NOT NULL,
	"notes" text,
	"created_by" text,
	"cancel_reason" text,
	"checked_in_at" timestamp with time zone,
	"created_at" timestamp with time zone NOT NULL,
	"updated_at" timestamp with time zone NOT NULL
);
--> statement-breakpoint
CREATE TABLE "services"."services" (
	"id" text PRIMARY KEY NOT NULL,
	"kind" text NOT NULL,
	"name" text NOT NULL,
	"description" text,
	"price" integer NOT NULL,
	"capacity" integer NOT NULL,
	"slots" jsonb NOT NULL,
	"on_date" text,
	"photo_url" text,
	"details" jsonb NOT NULL,
	"active" boolean NOT NULL,
	"visible_to_clients" boolean NOT NULL,
	"sort_order" integer NOT NULL,
	"updated_at" timestamp with time zone NOT NULL,
	"category" text DEFAULT '' NOT NULL,
	"icon_key" text,
	"photos" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"date_from" text,
	"date_to" text,
	"pay_options" jsonb DEFAULT '["now","arrival"]'::jsonb NOT NULL
);
--> statement-breakpoint
CREATE TABLE "services"."settings" (
	"key" text PRIMARY KEY NOT NULL,
	"value" jsonb NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_by" text
);
--> statement-breakpoint
CREATE UNIQUE INDEX "bookings_code_key" ON "services"."bookings" USING btree ("code");--> statement-breakpoint
CREATE INDEX "bookings_offering_idx" ON "services"."bookings" USING btree ("offering_id","date");--> statement-breakpoint
CREATE INDEX "bookings_user_idx" ON "services"."bookings" USING btree ("user_id","created_at");--> statement-breakpoint
CREATE INDEX "bookings_day_idx" ON "services"."bookings" USING btree ("date","status");--> statement-breakpoint
CREATE INDEX "services_sort_idx" ON "services"."services" USING btree ("sort_order","name");