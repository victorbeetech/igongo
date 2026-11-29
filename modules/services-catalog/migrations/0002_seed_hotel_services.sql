-- Removes the fake demo services copied in by 0001, then seeds the hotel's own
-- services, using only the names and wording of the hotel's app design.
--
-- Prices and capacities are NOT invented here: they are 0 until the super admin
-- sets them in the web admin (Services catalogue). Safari is hidden from guests
-- until the external Apex HTI booking system is connected.

-- 1. Remove the demo copies (their ids start with `demo-`). Old bookings keep their own name copy.
DELETE FROM "services"."services" WHERE "id" LIKE 'demo-%';
--> statement-breakpoint
-- 2. The hotel's own services (non-food).
INSERT INTO "services"."services" ("id","kind","name","description","price","capacity","slots","on_date","photo_url","details","active","visible_to_clients","sort_order","updated_at","category","icon_key","photos","date_from","date_to","pay_options") VALUES
('seed-executive-room','nights','Executive room','Executive rooms for overnight stays at Igongo Country Hotel.',0,0,'[]',NULL,NULL,'{}'::jsonb,true,true,10,now(),'Accommodation','bed','[]'::jsonb,NULL,NULL,'["now","arrival"]'::jsonb),
('seed-chalet','nights','Chalet','Chalet stays in the hotel grounds.',0,0,'[]',NULL,NULL,'{}'::jsonb,true,true,20,now(),'Accommodation','bed','[]'::jsonb,NULL,NULL,'["now","arrival"]'::jsonb),
('seed-erijukiro-museum','slot','Erijukiro Museum','Guided cultural tours at the Erijukiro Museum.',0,0,'[]',NULL,NULL,'{"hours":"10 AM to 6 PM"}'::jsonb,true,true,30,now(),'Culture','museum','[]'::jsonb,NULL,NULL,'["now","arrival"]'::jsonb),
('seed-eclipse-hill','enquiry','Eclipse Hill','Guided hike with the lore of Eclipse Hill. Priced per group.',0,0,'[]',NULL,NULL,'{"price":"Per group"}'::jsonb,true,true,40,now(),'Nature','hike','[]'::jsonb,NULL,NULL,'["now","arrival"]'::jsonb),
('seed-heated-pool','slot','Heated pool','Day pass and loungers at the heated pool. Open until 9 PM.',0,0,'[]',NULL,NULL,'{"hours":"Open till 9 PM"}'::jsonb,true,true,50,now(),'Pool','pool','[]'::jsonb,NULL,NULL,'["now","arrival"]'::jsonb),
('seed-spa-sauna','slot','Spa and sauna','Ankole herbal therapy and sauna sessions.',0,0,'[]',NULL,NULL,'{}'::jsonb,true,true,60,now(),'Wellness','spa','[]'::jsonb,NULL,NULL,'["now","arrival"]'::jsonb),
('seed-conferences','enquiry','Conferences, weddings and banquets','The hall and gardens for conferences, weddings and banquets. Priced by staff.',0,0,'[]',NULL,NULL,'{}'::jsonb,true,true,70,now(),'Events','groups','[]'::jsonb,NULL,NULL,'["now","arrival"]'::jsonb),
('seed-craft-village','stock','Craft Village','Horn and honey gifts from local artisans.',0,0,'[]',NULL,NULL,'{}'::jsonb,true,true,80,now(),'Craft Village','shop','[]'::jsonb,NULL,NULL,'["now","arrival"]'::jsonb),
('seed-safari','enquiry','Safari','Safari trips. Booked through the external Apex HTI system once it is connected.',0,0,'[]',NULL,NULL,'{}'::jsonb,true,false,90,now(),'Safari','safari','[]'::jsonb,NULL,NULL,'["arrival"]'::jsonb);
