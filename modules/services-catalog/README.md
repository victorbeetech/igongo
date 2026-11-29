# Services catalogue (admin-managed)

The super admin adds, edits, hides and deletes every bookable service. Nothing
is built into the app: the guest app and the Bookings tab show only the
services that exist here.

- **Routes** (`/api/services`): `GET /catalog`, `GET /catalog/:id`, `POST /catalog`,
  `PATCH /catalog/:id`, `DELETE /catalog/:id`, plus the booking kit's routes
  (`/offerings`, `/bookings`, `/check-in`, `/rules`) for booking, payment and check-in.
- **Booking types**: `kind` is the booking kit's kind: `nights` (stays), `slot`
  (time slots), `stock` (quantity) or `enquiry` (request, priced by staff).
- **Fields**: name, description, category, photos (cover first), icon key, price,
  capacity, slots, date window, pay options (`now`, `arrival`), sort order, visibility.
- **Data**: its own schema `services`: `services` (also the kit's offerings),
  `bookings`, `settings`. Demo services from the old booking modules are copied
  in by migration `0001_demo_services.sql` as ordinary editable, deletable rows.
- **Permissions**: `services.offerings.edit` (add, edit, delete), `services.bookings.view|create|edit|approve`, `services.settings.edit`.
- **Audit**: every add, change and delete goes to the Audit Trail.

Code: `domain/` (the model), `application/` (use cases and the port),
`infrastructure/` (Drizzle on Postgres), `presentation/` (routes and schemas).
