# HR Records (module 22)

The staff directory and each staff member's profile at work. Spec: [docs/modules/22-hr-records.md](../../docs/modules/22-hr-records.md).

- **Routes** (`/api/hr`): `GET /staff/me`, `GET /staff` (scoped search), `POST /staff` (enrol: next `IGG-0001` number, links the account and gives it the `staff-base` role), `GET /staff/:id`, `PATCH /staff/:id`.
- **Contract for other modules**: `StaffDirectory` in `packages/contracts/hr-records` (by user, by ID, active staff per department). Attendance, cards, meals and reports use only this.
- **Schema** `hr`: `staff`. People who leave are marked `left`, never deleted.
- **Permissions**: `hr-records.staff.view` (scope all, department or own), `.create`, `.edit`. Departments are free text until Locations & Departments (15) is built.

## Enrolling a person who already has the app

HR types the **ID shown on the person's Me profile** (6 to 10 digits) in the "Person's ID" box of Add staff. `POST /api/hr/staff` takes it as `accountNumber`: the account is found by that ID, the name and email left empty are filled in from it, the account is linked, and it gets the staff base role (which makes it a staff account; its email must be verified, as it is for Google and Apple sign-ups). An unknown ID is refused with "No one has this ID". The internal `userId` still works but must be a real account. `PATCH /api/hr/staff/:id` also takes `accountNumber` to link later, without changing the details already saved.
