# Preset portal design prompt: one portal per role

**Purpose:** the owner wants a preset portal for each of the 121 pre-made roles, not one generic staff set. This file is the prompt for the owner's design agent. It replaces the single staff set in [STAFF-SCREEN-DESIGN-PROMPT.md](STAFF-SCREEN-DESIGN-PROMPT.md) (its tokens, states, deliverables and real-data rules are kept here in Part A).

**Layout for copying:** Part A is the master prompt, shared by all. Each family in Part B is a section with its own rules and its roles. Each role has its own block. The copy page joins Part A with a family section or a role block, so every copy is complete on its own. Keep the headings as they are.

**Sources:** the role list and every home tile are read from [docs/roles](roles/README.md) (the role files), so the tiles here match the role files. Tokens come from [docs/design/theme.md](design/theme.md). The owner's rules: every portal has a Notice board tab, the bottom bar has at most 5 tabs with visible labels, and the Me screen has Switch to Guest App.

**Counts for the design agent:** 121 roles, 8 families, 121 home screens in light and dark (242 folders, 484 files), plus the shared screens once, and the family screens once per family.

---

## Part A: Master prompt (shared by every portal)

Copy this part first. It is the same for every role. The role sections below add the role's tiles and screens.

```text
You are designing the portal for one role of the Igongo app: the phone app used by the staff, managers, board and partners of Igongo Country Hotel & Cultural Centre, Biharwe, Mbarara, Uganda. You will design a portal for the role named in the section that follows this prompt, using the shared shell, look and components below. Produce a Tailwind HTML file and a PNG, in light and dark mode.

APP CONTEXT
- One app for everyone. Each account holds one or more roles, and the app builds each person's home from the tiles of their roles. A person with two roles sees the tiles of both. Design the home as a tile grid that works with 1 tile or 20.
- Users stand, work in bright sun, hurry, and sometimes have wet hands. Canvas: 390 x 844 phone. 16 px side gutter. No horizontal scrolling. Every screen must still work at 1.5 x text size.
- Phone only. Big reports and admin pages live on the web portal, so the phone shows queues, lists, approvals and actions.

LOOK: one look for every role
Use these tokens only. Do not pick any other colour, size or font.
- Igongo red (primary): #B8292F in both modes. Deep red #8F292A. Red container #F7E1DF (light) / #5A1616 (dark).
- Red text (small red words and links): #B8292F in light. In dark, use cream #F6F1EC with a red underline or icon. Red itself never changes.
- Charcoal (secondary): #222323 (light) / cream #F6F1EC (dark).
- Background: #F6F1EC (light) / #1A1210 (dark). Surface (cards, sheets): #FFFFFF / #241A17.
- Text: #1C1C1C / #F6F1EC. Muted text: #665C56 / #B3A69F. Border: #E2D9D1 / #3D302B. Outline (field and switch edges): #857A73 / #857670.
- Success (on duty, paid, approved): #256B43 / #6CC08F. Warning (late, pending, low stock): #855600 / #E0B25A. Error (refused, failed, overdue): #B3261E / #FF8A80. Text on error: #FFFFFF / #1A1210. Info: #2F6690 / #8DB9DE.
- Type: Lato for everything. Cinzel only for one display moment per app area (splash, welcome title, one big dashboard number). Never Cinzel for normal text.
- Display 26 Cinzel. Headline 20 Lato Bold (screen titles). Title 16 Lato Semibold (card titles, section headers). Subtitle 14 Lato Semibold (list item names). Body 13 Lato (14 minimum on the kitchen ticket board). Label 12 Lato Medium (buttons, chips, tabs, form labels). Caption 11 Lato (timestamps, hints). Never below 11.
- Tabular figures for money, counts and times.
- Corners: 6 for small items, 10 for buttons and cards, 16 for sheets. Spacing steps: 2, 4, 8, 12, 16, 24, 32.
- Tap targets: at least 44 x 44, 48 x 48 where possible.
- Icons: one outline icon set, 24 px, with a word next to every action icon.
- Logo: only the Igongo logo from the brand kit. The spiral is the loading indicator.
- Motion: 120 to 320 ms. Show a still frame for reduced motion.

SHELL (the same for every role)
- Top bar: screen title (Headline). Back arrow only on pages opened from a tab. Bell on the right with an unread dot.
- Bottom bar: 4 fixed tabs, Home, Tasks, Notice board, Me, and at most one role-specific fifth tab. Every portal has the Notice board tab. Labels always visible. Active tab in Igongo red. Maximum 5 tabs. The family section says which fifth tab applies. Design the bar with 4 tabs and with 5 tabs.
- Home: a grid of tiles, two per row, all the same size. Each tile: outline icon, title on one line, and a status line in Caption (for example "3 open" or "On duty") with a live value.
- Tasks: list of open tasks with a status chip and due time. Task detail: details, Mark done button, confirm dialog if the task is overdue.
- Notice board: list of posts with an unread dot; post detail with Mark as read. Read receipts are not shown on the phone.
- Me: profile card (name, staff number, roles), My card (the staff card), text size, theme (light, dark or phone setting), "Switch to Guest App" (and "Switch to Staff App" when in guest view), signed-in devices, sign out. Payslips open only after a PIN or fingerprint.
- Offline banner at the top of any screen when there is no connection, with the time of the last sync. Actions that can wait show "Saved, will sync".

STATES: every data screen needs these, as separate frames when they differ
- Loading: grey skeleton blocks in the shape of the content. Full-page waits use the Igongo spiral.
- Empty: an icon, one short line saying what is empty and why, and one button if an action helps.
- Error: an icon, a plain message, and a Try again button.
- Denied: "You do not have access to this" with the role name. No data is shown.
- Actions that change data: a confirm dialog for risky actions (void, refund, remove, panic). A toast for success and for failure.

REAL DATA RULES
- Every number, name, price, time and list comes from the live API. Sample text may appear in the mockups only to show the layout. The builder will not hard-code it.
- Money: UGX with thousand separators, for example "UGX 45,000". Prices include VAT (18%). Show "Includes VAT (18%)" where a price is shown. Never add tax on top.
- Long names: at most two lines, then an ellipsis. Never cut a word in half.
- Times: 24-hour clock, Africa/Kampala time.

SHARED SCREENS (design once, reused by every role)
- Shell: Home, Tasks, Task detail, Notice board, Notice detail, Me, Switch to Guest App confirm, Sign out confirm, Offline banner.
- Components: top bar, tab bar, tile, list row, card, status chip (words plus icon), button (primary, secondary, danger), scan frame, result banner, toast, confirm dialog, loading, empty and error blocks.
- Base staff screens for every staff role: clock in (tap card, scan QR or use the phone at a station; result: welcome, late or refused, with the reason), My attendance, My shifts, My leave, My pay (PIN or fingerprint first), My meals, Report a fault (photo, place, urgency), Panic button (press and hold to confirm), SOPs and knowledge base.

DELIVERABLES
For the role, two versions at 390 x 844: light and dark.
- Folder per portal: portals/<role_key>/home-light/ and portals/<role_key>/home-dark/.
- In each folder: code.html (one file, Tailwind via the CDN, with the tokens above in the Tailwind config as colours and font families, and no hex colour anywhere else) and screen.png (390 x 844).
- Shared screens once: shared/<screen_slug>-light/ and shared/<screen_slug>-dark/.
- Family screens once per family: families/<family_slug>/<screen_slug>-light/ and -dark/.
- File and folder names: lowercase with underscores (for example portals/waiter/home-light/).
- One index.html that shows the role home screens in a grid, light and dark side by side, with the role name and family. Also one table per role: role, tiles, fifth tab, the live data each tile reads, the action each tile triggers.

RULES
- Reuse one component set and one shell. Each portal differs only by its tiles, status lines, fifth tab and its role-specific screens. Do not draw a one-off where a component works.
- Every list works for 1 item or 100 items.
- Do not invent roles or screens beyond this prompt. If one is missing, mark it "NEW: reason" in the index.
- Text and icons meet WCAG AA contrast in both modes.
- Every button says what it does in words ("Take payment", "Send to kitchen", "Mark ready"), never only an icon.
- Errors always show an icon and words, never colour alone.
- Do not add a logo, colour, font size or font that is not in this prompt.
```

## Part B: Families and roles

Each family below lists its bottom navigation, its family screens and every role of that family, with its home tiles.

## Family: System

Roles in this family: 2. Copy this section with Part A to get a complete prompt for each role in the family.

Bottom navigation for this family: Home, Tasks, Notice board, Me, plus Audit (Internal Auditor) or Modules (Super Admin) as the fifth tab.

Family screens (design once per family, in families/system/<screen_slug>-light and -dark):
- Audit alerts list and alert detail (what changed, who, when, Accept or Escalate; confirm dialog for Escalate).
- Module health list (each module: OK, Warning, Offline, with words and icon; Try again).
- Pending change sets (approve or decline; confirm dialog).
- Role holders list (role name, person, last changed; Denied state for anyone without access).
- Devices offline list (device name, station, last seen).
- Integrations status (name, status word, last successful sync).

Roles:

### Super Admin

- Role key: `super_admin` · Family: System · Source: docs/roles/super-admin.md
- Home tiles, in this order (each tile opens its own screen):
  1. Module health
  2. Pending change sets
  3. Role builder
  4. Recent audit alerts
  5. Integrations status
  6. Devices offline
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/super_admin/home-light/ and portals/super_admin/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Internal Auditor

- Role key: `system_auditor` · Family: System · Source: docs/roles/system-auditor.md
- Home tiles, in this order (each tile opens its own screen):
  1. Audit alerts
  2. Voids and refunds this week
  3. Cash-up variances
  4. Payroll changes
  5. Role changes
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/system_auditor/home-light/ and portals/system_auditor/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.


---

## Family: Leadership

Roles in this family: 5. Copy this section with Part A to get a complete prompt for each role in the family.

Bottom navigation for this family: Home, Tasks, Notice board, Me, Approvals (fifth tab, with a count badge).

Family screens (design once per family, in families/leadership/<screen_slug>-light and -dark):
- Dashboard summary cards (tiles with one large number each; Cinzel display number allowed once per screen).
- Approvals queue (list, amount with UGX and "Includes VAT (18%)" where a price is shown; approve or decline opens request detail).
- Request detail (requester, amount, reason, history; Approve and Decline buttons; confirm dialog for Decline).
- Staff on duty and late list (name, role, clock-in time, Late chip).
- Open complaints and open faults lists (urgency chip, age, Assign button).
- Department report to sign (summary, Sign button, confirm dialog).

Roles:

### Board of Directors

- Role key: `board_of_directors` · Family: Leadership · Source: docs/roles/board-of-directors.md
- Home tiles, in this order (each tile opens its own screen):
  1. Board dashboard (revenue, occupancy, guest rating, staff count)
  2. Board meeting papers
  3. Decisions awaiting the board
  4. Monthly report from the CEO
  5. Notice board
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/board_of_directors/home-light/ and portals/board_of_directors/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Chief Executive Officer

- Role key: `ceo` · Family: Leadership · Source: docs/roles/ceo.md
- Home tiles, in this order (each tile opens its own screen):
  1. Business dashboard
  2. Approvals waiting for me
  3. Department daily digest
  4. Guest satisfaction
  5. Cash position
  6. Notice board
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/ceo/home-light/ and portals/ceo/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Senior Manager

- Role key: `senior_manager` · Family: Leadership · Source: docs/roles/senior-manager.md
- Home tiles, in this order (each tile opens its own screen):
  1. My departments dashboard
  2. Approvals waiting for me
  3. Daily reports to sign
  4. Open faults
  5. Staff on duty now
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/senior_manager/home-light/ and portals/senior_manager/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### General Manager (GM)

- Role key: `general_manager` · Family: Leadership · Source: docs/roles/general-manager.md
- Home tiles, in this order (each tile opens its own screen):
  1. GM daily dashboard
  2. Approvals waiting for me
  3. Staff on duty and late today
  4. Today's sales by outlet
  5. Today's arrivals, events and pre-orders
  6. Open complaints
  7. Open faults
  8. Department reports
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/general_manager/home-light/ and portals/general_manager/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Assistant General Manager

- Role key: `assistant_gm` · Family: Leadership · Source: docs/roles/assistant-gm.md
- Home tiles, in this order (each tile opens its own screen):
  1. Operations dashboard
  2. Approvals waiting for me
  3. Staff on duty
  4. Today's events and pre-orders
  5. Open faults
  6. Complaints
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/assistant_gm/home-light/ and portals/assistant_gm/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.


---

## Family: Department managers

Roles in this family: 16. Copy this section with Part A to get a complete prompt for each role in the family.

Bottom navigation for this family: Home, Tasks, Notice board, Me, Approvals (fifth tab, with a count badge).

Family screens (design once per family, in families/department_managers/<screen_slug>-light and -dark):
- Area dashboard tiles (number and status line per tile; live API only).
- Approvals queue and request detail (as in Leadership).
- Team on duty and late list (name, role, status chip).
- Open queue for the area (faults, complaints, reservations, cases: list, filter by urgency, assign).
- Department daily report to sign (summary, Sign button, confirm dialog).
- Empty state for each list ("No open faults in your area today", with a Refresh button).

Roles:

### Restaurant & F&B Manager

- Role key: `fnb_manager` · Family: Department managers · Source: docs/roles/fnb-manager.md
- Home tiles, in this order (each tile opens its own screen):
  1. Sales today by outlet
  2. Orders and pre-orders now
  3. Table reservations today
  4. Late orders
  5. Staff on duty (F&B)
  6. Guest ratings (food)
  7. Daily report to sign
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/fnb_manager/home-light/ and portals/fnb_manager/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Executive Chef (Kitchen Head)

- Role key: `executive_chef` · Family: Department managers · Source: docs/roles/executive-chef.md
- Home tiles, in this order (each tile opens its own screen):
  1. Kitchen tickets now
  2. Pre-orders due in the next 2 hours
  3. Buffet and event production today
  4. Staff meals forecast
  5. Items out today
  6. Waste today
  7. Kitchen inspection
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/executive_chef/home-light/ and portals/executive_chef/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Events & Conferences Manager

- Role key: `events_manager` · Family: Department managers · Source: docs/roles/events-manager.md
- Home tiles, in this order (each tile opens its own screen):
  1. Enquiries to answer
  2. Events this week
  3. Venue calendar
  4. Deposits due
  5. Wristbands assigned
  6. Event tasks overdue
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/events_manager/home-light/ and portals/events_manager/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Museum & Cultural Centre Manager

- Role key: `museum_manager` · Family: Department managers · Source: docs/roles/museum-manager.md
- Home tiles, in this order (each tile opens its own screen):
  1. Visitors today
  2. Tours booked
  3. Group and school bookings
  4. Guides on duty
  5. Exhibit content
  6. Ratings
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/museum_manager/home-light/ and portals/museum_manager/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Front Office Manager

- Role key: `front_office_manager` · Family: Department managers · Source: docs/roles/front-office-manager.md
- Home tiles, in this order (each tile opens its own screen):
  1. Arrivals and departures today
  2. App bookings waiting for APEX
  3. Guest requests open
  4. WhatsApp chats waiting
  5. Complaints
  6. Lost and found
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/front_office_manager/home-light/ and portals/front_office_manager/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Executive Housekeeper

- Role key: `housekeeping_manager` · Family: Department managers · Source: docs/roles/housekeeping-manager.md
- Home tiles, in this order (each tile opens its own screen):
  1. Room board
  2. Rooms to inspect
  3. Attendant assignments
  4. Guest requests (housekeeping)
  5. Laundry today
  6. Lost and found
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/housekeeping_manager/home-light/ and portals/housekeeping_manager/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Pool Supervisor

- Role key: `pool_manager` · Family: Department managers · Source: docs/roles/pool-manager.md
- Home tiles, in this order (each tile opens its own screen):
  1. Swimmers now and capacity
  2. Passes sold today
  3. Lifeguards on duty
  4. Water tests due
  5. Incidents
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/pool_manager/home-light/ and portals/pool_manager/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Spa Manager (Humura)

- Role key: `spa_manager` · Family: Department managers · Source: docs/roles/spa-manager.md
- Home tiles, in this order (each tile opens its own screen):
  1. Appointments today
  2. Therapist schedule
  3. No-shows
  4. Ratings
  5. Sales today
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/spa_manager/home-light/ and portals/spa_manager/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Crafts & Bookshop Manager

- Role key: `crafts_manager` · Family: Department managers · Source: docs/roles/crafts-manager.md
- Home tiles, in this order (each tile opens its own screen):
  1. Sales today
  2. Online orders
  3. Items running low
  4. Artisan balances
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/crafts_manager/home-light/ and portals/crafts_manager/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Security Manager

- Role key: `security_manager` · Family: Department managers · Source: docs/roles/security-manager.md
- Home tiles, in this order (each tile opens its own screen):
  1. Who is on site now
  2. Visitors inside
  3. Patrols today
  4. Incidents open
  5. Refused entries
  6. Keys out
  7. Panic alerts
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/security_manager/home-light/ and portals/security_manager/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Maintenance Manager (Chief Engineer)

- Role key: `maintenance_manager` · Family: Department managers · Source: docs/roles/maintenance-manager.md
- Home tiles, in this order (each tile opens its own screen):
  1. Open faults by urgency
  2. Faults overdue
  3. Jobs today
  4. Planned maintenance due
  5. Technicians on duty
  6. Repair costs this month
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/maintenance_manager/home-light/ and portals/maintenance_manager/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### HR Manager

- Role key: `hr_manager` · Family: Department managers · Source: docs/roles/hr-manager.md
- Home tiles, in this order (each tile opens its own screen):
  1. Staff count and changes
  2. Contracts expiring
  3. Leave today
  4. Attendance exceptions
  5. Recruitment pipeline
  6. Open cases
  7. Probation reviews due
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/hr_manager/home-light/ and portals/hr_manager/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Finance & Accounts Manager

- Role key: `finance_manager` · Family: Department managers · Source: docs/roles/finance-manager.md
- Home tiles, in this order (each tile opens its own screen):
  1. Takings today by method
  2. Cash-up variances
  3. Refunds to approve
  4. Overdue invoices
  5. Petty cash floats
  6. Payroll run status
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/finance_manager/home-light/ and portals/finance_manager/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### IT Manager

- Role key: `it_manager` · Family: Department managers · Source: docs/roles/it-manager.md
- Home tiles, in this order (each tile opens its own screen):
  1. Devices offline
  2. Integration status
  3. Card printing queue
  4. IT faults
  5. Backups
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/it_manager/home-light/ and portals/it_manager/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Sales & Marketing Manager

- Role key: `sales_marketing_manager` · Family: Department managers · Source: docs/roles/sales-marketing-manager.md
- Home tiles, in this order (each tile opens its own screen):
  1. Leads and enquiries
  2. Corporate accounts
  3. Campaign results
  4. Active promotions
  5. Review scores
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/sales_marketing_manager/home-light/ and portals/sales_marketing_manager/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Delivery & Transport Manager

- Role key: `logistics_manager` · Family: Department managers · Source: docs/roles/logistics-manager.md
- Home tiles, in this order (each tile opens its own screen):
  1. Live rider map
  2. Deliveries now and late
  3. Riders online
  4. Trips today
  5. Vehicle service due
  6. Rider cash to hand in
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/logistics_manager/home-light/ and portals/logistics_manager/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.


---

## Family: Supervisors and officers

Roles in this family: 23. Copy this section with Part A to get a complete prompt for each role in the family.

Bottom navigation for this family: Home, Tasks, Notice board, Me, Team (fifth tab: the people on duty in the role's team).

Family screens (design once per family, in families/supervisors_and_officers/<screen_slug>-light and -dark):
- Team on duty list (name, clock-in time, status chip: On duty, Late, Absent).
- Team progress list (tasks done of total per person, Caption line).
- Queue screens named by the role tiles (for example Overdue invoices, Shift swaps to approve, Leave requests): list, detail, approve or decline with a confirm dialog and a toast.
- Request detail (requester, reason, attachments, history).

Roles:

### Department Supervisor (template)

- Role key: `department_supervisor` · Family: Supervisors and officers · Source: docs/roles/department-supervisor.md
- Home tiles, in this order (each tile opens its own screen):
  1. My team on duty
  2. Late and absent today
  3. Daily reports to sign
  4. Tasks overdue
  5. Shift swaps to approve
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/department_supervisor/home-light/ and portals/department_supervisor/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Sous Chef

- Role key: `sous_chef` · Family: Supervisors and officers · Source: docs/roles/sous-chef.md
- Home tiles, in this order (each tile opens its own screen):
  1. Kitchen tickets now
  2. Pre-orders due
  3. Items out today
  4. Kitchen staff on shift
  5. Waste today
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/sous_chef/home-light/ and portals/sous_chef/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Restaurant Supervisor

- Role key: `restaurant_supervisor` · Family: Supervisors and officers · Source: docs/roles/restaurant-supervisor.md
- Home tiles, in this order (each tile opens its own screen):
  1. Table map
  2. Orders waiting
  3. Bills asked
  4. Waiters on shift
  5. Reservations next 2 hours
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/restaurant_supervisor/home-light/ and portals/restaurant_supervisor/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Housekeeping Supervisor

- Role key: `housekeeping_supervisor` · Family: Supervisors and officers · Source: docs/roles/housekeeping-supervisor.md
- Home tiles, in this order (each tile opens its own screen):
  1. Rooms to inspect
  2. Attendant progress
  3. Guest requests (housekeeping)
  4. Out of order rooms
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/housekeeping_supervisor/home-light/ and portals/housekeeping_supervisor/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Security Supervisor

- Role key: `security_supervisor` · Family: Supervisors and officers · Source: docs/roles/security-supervisor.md
- Home tiles, in this order (each tile opens its own screen):
  1. Guards on shift
  2. Patrol progress
  3. Visitors inside
  4. Incidents today
  5. Refused entries
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/security_supervisor/home-light/ and portals/security_supervisor/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Events Coordinator

- Role key: `events_coordinator` · Family: Supervisors and officers · Source: docs/roles/events-coordinator.md
- Home tiles, in this order (each tile opens its own screen):
  1. My events
  2. Run sheet today
  3. Guest list check-in
  4. Wristband scans
  5. Event tasks
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/events_coordinator/home-light/ and portals/events_coordinator/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### HR Officer

- Role key: `hr_officer` · Family: Supervisors and officers · Source: docs/roles/hr-officer.md
- Home tiles, in this order (each tile opens its own screen):
  1. New staff to enrol
  2. Documents expiring
  3. Leave requests
  4. Attendance corrections
  5. Card requests
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/hr_officer/home-light/ and portals/hr_officer/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Payroll Officer

- Role key: `payroll_officer` · Family: Supervisors and officers · Source: docs/roles/payroll-officer.md
- Home tiles, in this order (each tile opens its own screen):
  1. Pay run status
  2. Approved hours to import
  3. Advances to pay
  4. Statement requests
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/payroll_officer/home-light/ and portals/payroll_officer/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Accountant

- Role key: `accountant` · Family: Supervisors and officers · Source: docs/roles/accountant.md
- Home tiles, in this order (each tile opens its own screen):
  1. Invoices due
  2. Cash-ups to check
  3. Petty cash claims
  4. Settlement reports
  5. Exports
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/accountant/home-light/ and portals/accountant/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Reservations Officer

- Role key: `reservations_officer` · Family: Supervisors and officers · Source: docs/roles/reservations-officer.md
- Home tiles, in this order (each tile opens its own screen):
  1. New bookings
  2. Bookings waiting for APEX
  3. Deposits due
  4. Enquiries
  5. WhatsApp chats
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/reservations_officer/home-light/ and portals/reservations_officer/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Guest Relations Officer

- Role key: `guest_relations_officer` · Family: Supervisors and officers · Source: docs/roles/guest-relations-officer.md
- Home tiles, in this order (each tile opens its own screen):
  1. VIPs in house
  2. Complaints open
  3. Low ratings today
  4. Birthdays this week
  5. Loyalty sign-ups
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/guest_relations_officer/home-light/ and portals/guest_relations_officer/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### IT Support Officer

- Role key: `it_support` · Family: Supervisors and officers · Source: docs/roles/it-support.md
- Home tiles, in this order (each tile opens its own screen):
  1. Devices offline
  2. Card print queue
  3. IT faults
  4. Printer status
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/it_support/home-light/ and portals/it_support/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Delivery Dispatcher

- Role key: `dispatcher` · Family: Supervisors and officers · Source: docs/roles/dispatcher.md
- Home tiles, in this order (each tile opens its own screen):
  1. Orders ready for pickup
  2. Live rider map
  3. Late deliveries
  4. Riders online
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/dispatcher/home-light/ and portals/dispatcher/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Sales Executive

- Role key: `sales_executive` · Family: Supervisors and officers · Source: docs/roles/sales-executive.md
- Home tiles, in this order (each tile opens its own screen):
  1. My leads
  2. My corporate accounts
  3. Quotes waiting
  4. Events I sold
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/sales_executive/home-light/ and portals/sales_executive/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Museum Curator

- Role key: `museum_curator` · Family: Supervisors and officers · Source: docs/roles/museum-curator.md
- Home tiles, in this order (each tile opens its own screen):
  1. Exhibit content
  2. Inspections due
  3. Report a fault
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/museum_curator/home-light/ and portals/museum_curator/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Night Auditor

- Role key: `night_auditor` · Family: Supervisors and officers · Source: docs/roles/night-auditor.md
- Home tiles, in this order (each tile opens its own screen):
  1. Cash-ups to check
  2. Takings today by method
  3. Voids and refunds this week
  4. App bookings waiting for APEX
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/night_auditor/home-light/ and portals/night_auditor/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Health and Safety Officer

- Role key: `health_safety_officer` · Family: Supervisors and officers · Source: docs/roles/health-safety-officer.md
- Home tiles, in this order (each tile opens its own screen):
  1. Inspections due
  2. Incidents open
  3. Open faults by urgency
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/health_safety_officer/home-light/ and portals/health_safety_officer/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Procurement Officer

- Role key: `procurement_officer` · Family: Supervisors and officers · Source: docs/roles/procurement-officer.md
- Home tiles, in this order (each tile opens its own screen):
  1. Low stock
  2. Deliveries expected today
  3. Quotes waiting
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/procurement_officer/home-light/ and portals/procurement_officer/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Credit Controller

- Role key: `credit_controller` · Family: Supervisors and officers · Source: docs/roles/credit-controller.md
- Home tiles, in this order (each tile opens its own screen):
  1. Overdue invoices
  2. Corporate accounts
  3. Deposits due
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/credit_controller/home-light/ and portals/credit_controller/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Social Media and Content Officer

- Role key: `social_media_officer` · Family: Supervisors and officers · Source: docs/roles/social-media-officer.md
- Home tiles, in this order (each tile opens its own screen):
  1. Campaign results
  2. Review scores
  3. Active promotions
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/social_media_officer/home-light/ and portals/social_media_officer/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Personal Assistant to the GM

- Role key: `personal_assistant` · Family: Supervisors and officers · Source: docs/roles/personal-assistant.md
- Home tiles, in this order (each tile opens its own screen):
  1. Board meeting papers
  2. Approvals waiting for me
  3. Tasks
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/personal_assistant/home-light/ and portals/personal_assistant/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Board Secretary

- Role key: `company_secretary` · Family: Supervisors and officers · Source: docs/roles/company-secretary.md
- Home tiles, in this order (each tile opens its own screen):
  1. Board meeting papers
  2. Decisions awaiting the board
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/company_secretary/home-light/ and portals/company_secretary/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Tours and Experiences Coordinator

- Role key: `tour_coordinator` · Family: Supervisors and officers · Source: docs/roles/tour-coordinator.md
- Home tiles, in this order (each tile opens its own screen):
  1. Tours booked
  2. Group and school bookings
  3. Guides on duty
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/tour_coordinator/home-light/ and portals/tour_coordinator/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.


---

## Family: Everyone

Roles in this family: 1. Copy this section with Part A to get a complete prompt for each role in the family.

Bottom navigation for this family: Home, Tasks, Notice board, Me (four tabs; add no fifth tab).

Family screens (design once per family, in families/everyone/<screen_slug>-light and -dark):
- Base staff screens (shared by every staff role, see the master prompt): clock in, My attendance, My shifts, My leave, My pay (PIN or fingerprint first), My meals, Report a fault, Panic button (press and hold to confirm).

Roles:

### Every Staff Member (base role)

- Role key: `staff_base` · Family: Everyone · Source: docs/roles/staff-base.md
- Home tiles, in this order (each tile opens its own screen):
  1. Clock-in status
  2. My shift today
  3. My tasks
  4. Notice board
  5. My leave balance
  6. My payslips
  7. Report a fault
  8. Switch to client view
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/staff_base/home-light/ and portals/staff_base/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.


---

## Family: Frontline staff

Roles in this family: 66. Copy this section with Part A to get a complete prompt for each role in the family.

Bottom navigation for this family: Home, Tasks, Notice board, Me, plus one work tab (fifth tab) for the role's main queue, labelled in 12 characters or fewer (for example Tickets, Tables, Scan, Jobs, Rooms).

Family screens (design once per family, in families/frontline_staff/<screen_slug>-light and -dark):
- Kitchen ticket board: large text (body 14 minimum), timer per ticket, station name, tap to start and tap to mark ready, empty state "No tickets right now".
- Order entry (categories, item with add-ons and a note, table or room, Send to kitchen).
- Table map and table card (status chips with words, open bill, Take payment).
- Take payment: cash, mobile money, card; receipt sent or printed; confirm dialog above a set amount.
- Production list and waste entry (quantity, reason, Save waste; toast).
- Scan screen (clear frame; result banner: green "Welcome", amber "Check", red "Refused" with the reason; words, not colour alone).
- Room card (room status: clean, dirty, inspected, out of order, each with an icon and a word), checklist, linen count.
- Asset scan (QR tag, asset card, Report a fault, Sign out and Sign in).
- Job card (status, photos, parts used, Mark done).
- Delivery screens: large Go online switch, route card with Navigate, proof of delivery (photo and receiver name), cash collected, trip log.
- Event screens: guest list check-in (large in and out counts), wristband link and collect, run sheet.
- Staff meal claim (card tap, result: served, or already claimed today).
- Pool and museum screens: swimmers now (count), water test form, ticket scan, group list.

Roles:

### Receptionist

- Role key: `receptionist` · Family: Frontline staff · Source: docs/roles/receptionist.md
- Home tiles, in this order (each tile opens its own screen):
  1. Arrivals today
  2. Guest requests
  3. WhatsApp chats
  4. New client account
  5. Take payment
  6. Lost and found
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/receptionist/home-light/ and portals/receptionist/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Concierge Agent (WhatsApp and chat)

- Role key: `concierge_agent` · Family: Frontline staff · Source: docs/roles/concierge-agent.md
- Home tiles, in this order (each tile opens its own screen):
  1. Chats waiting
  2. My open chats
  3. Guest requests
  4. Send payment link
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/concierge_agent/home-light/ and portals/concierge_agent/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Porter / Bell Attendant

- Role key: `porter` · Family: Frontline staff · Source: docs/roles/porter.md
- Home tiles, in this order (each tile opens its own screen):
  1. Requests assigned to me
  2. Arrivals today
  3. Lost and found
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/porter/home-light/ and portals/porter/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Room Attendant

- Role key: `room_attendant` · Family: Frontline staff · Source: docs/roles/room-attendant.md
- Home tiles, in this order (each tile opens its own screen):
  1. My rooms today
  2. Guest requests for my rooms
  3. Report a fault
  4. Found an item
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/room_attendant/home-light/ and portals/room_attendant/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Cleaner (public areas)

- Role key: `cleaner` · Family: Frontline staff · Source: docs/roles/cleaner.md
- Home tiles, in this order (each tile opens its own screen):
  1. My cleaning round
  2. Checklist
  3. Report a fault
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/cleaner/home-light/ and portals/cleaner/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Laundry Attendant

- Role key: `laundry_attendant` · Family: Frontline staff · Source: docs/roles/laundry-attendant.md
- Home tiles, in this order (each tile opens its own screen):
  1. Laundry orders
  2. Linen counts
  3. Ready for return
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/laundry_attendant/home-light/ and portals/laundry_attendant/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Chef (Chef de Partie)

- Role key: `chef` · Family: Frontline staff · Source: docs/roles/chef.md
- Home tiles, in this order (each tile opens its own screen):
  1. My station tickets
  2. Pre-orders due
  3. Mark item out
  4. Record waste
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/chef/home-light/ and portals/chef/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Cook

- Role key: `cook` · Family: Frontline staff · Source: docs/roles/cook.md
- Home tiles, in this order (each tile opens its own screen):
  1. Tickets now
  2. Production list today
  3. Staff meals count
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/cook/home-light/ and portals/cook/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Kitchen Steward

- Role key: `kitchen_steward` · Family: Frontline staff · Source: docs/roles/kitchen-steward.md
- Home tiles, in this order (each tile opens its own screen):
  1. Cleaning checklist
  2. Report a fault
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/kitchen_steward/home-light/ and portals/kitchen_steward/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Waiter / Waitress

- Role key: `waiter` · Family: Frontline staff · Source: docs/roles/waiter.md
- Home tiles, in this order (each tile opens its own screen):
  1. My tables
  2. New order
  3. Orders ready to serve
  4. Call waiter alerts
  5. Take payment
  6. My cash-up
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/waiter/home-light/ and portals/waiter/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Bartender

- Role key: `bartender` · Family: Frontline staff · Source: docs/roles/bartender.md
- Home tiles, in this order (each tile opens its own screen):
  1. Bar tickets
  2. New order
  3. Take payment
  4. My cash-up
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/bartender/home-light/ and portals/bartender/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Barista

- Role key: `barista` · Family: Frontline staff · Source: docs/roles/barista.md
- Home tiles, in this order (each tile opens its own screen):
  1. Coffee tickets
  2. New order
  3. Take payment
  4. My cash-up
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/barista/home-light/ and portals/barista/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Cashier

- Role key: `cashier` · Family: Frontline staff · Source: docs/roles/cashier.md
- Home tiles, in this order (each tile opens its own screen):
  1. Take payment
  2. Open bills
  3. Receipts today
  4. Open shift
  5. My cash-up
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/cashier/home-light/ and portals/cashier/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Delivery Rider

- Role key: `delivery_rider` · Family: Frontline staff · Source: docs/roles/delivery-rider.md
- Home tiles, in this order (each tile opens its own screen):
  1. Go online
  2. My deliveries
  3. Navigate
  4. Proof of delivery
  5. Cash collected
  6. My earnings
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/delivery_rider/home-light/ and portals/delivery_rider/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Driver

- Role key: `driver` · Family: Frontline staff · Source: docs/roles/driver.md
- Home tiles, in this order (each tile opens its own screen):
  1. My trips today
  2. Start trip
  3. Fuel record
  4. Report a vehicle fault
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/driver/home-light/ and portals/driver/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Gatekeeper

- Role key: `gatekeeper` · Family: Frontline staff · Source: docs/roles/gatekeeper.md
- Home tiles, in this order (each tile opens its own screen):
  1. Scan card or wristband
  2. Register visitor
  3. Visitors inside
  4. Vehicle log
  5. Expected arrivals
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/gatekeeper/home-light/ and portals/gatekeeper/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Security Guard

- Role key: `security_guard` · Family: Frontline staff · Source: docs/roles/security-guard.md
- Home tiles, in this order (each tile opens its own screen):
  1. My patrol route
  2. Scan checkpoint
  3. Scan card or wristband
  4. Report incident
  5. Panic button
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/security_guard/home-light/ and portals/security_guard/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Electrician

- Role key: `electrician` · Family: Frontline staff · Source: docs/roles/electrician.md
- Home tiles, in this order (each tile opens its own screen):
  1. My jobs
  2. Electrical faults
  3. Planned jobs due
  4. Scan an asset
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/electrician/home-light/ and portals/electrician/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Plumber

- Role key: `plumber` · Family: Frontline staff · Source: docs/roles/plumber.md
- Home tiles, in this order (each tile opens its own screen):
  1. My jobs
  2. Plumbing faults
  3. Planned jobs due
  4. Scan an asset
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/plumber/home-light/ and portals/plumber/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Water Systems Technician

- Role key: `water_technician` · Family: Frontline staff · Source: docs/roles/water-technician.md
- Home tiles, in this order (each tile opens its own screen):
  1. My jobs
  2. Water faults
  3. Tank and pump checks
  4. Pool plant checks
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/water_technician/home-light/ and portals/water_technician/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Carpenter

- Role key: `carpenter` · Family: Frontline staff · Source: docs/roles/carpenter.md
- Home tiles, in this order (each tile opens its own screen):
  1. My jobs
  2. Carpentry faults
  3. Scan an asset
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/carpenter/home-light/ and portals/carpenter/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### General Maintenance Technician

- Role key: `maintenance_technician` · Family: Frontline staff · Source: docs/roles/maintenance-technician.md
- Home tiles, in this order (each tile opens its own screen):
  1. My jobs
  2. Open faults
  3. Planned jobs due
  4. Scan an asset
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/maintenance_technician/home-light/ and portals/maintenance_technician/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Groundskeeper / Gardener

- Role key: `groundskeeper` · Family: Frontline staff · Source: docs/roles/groundskeeper.md
- Home tiles, in this order (each tile opens its own screen):
  1. My tasks today
  2. Grounds checklist
  3. Report a fault
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/groundskeeper/home-light/ and portals/groundskeeper/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Lifeguard

- Role key: `lifeguard` · Family: Frontline staff · Source: docs/roles/lifeguard.md
- Home tiles, in this order (each tile opens its own screen):
  1. Swimmers now
  2. Scan pass or wristband
  3. Water test
  4. Report incident
  5. Panic button
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/lifeguard/home-light/ and portals/lifeguard/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Spa Therapist

- Role key: `spa_therapist` · Family: Frontline staff · Source: docs/roles/spa-therapist.md
- Home tiles, in this order (each tile opens its own screen):
  1. My appointments today
  2. Guest health notes
  3. My schedule
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/spa_therapist/home-light/ and portals/spa_therapist/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Museum Guide

- Role key: `museum_guide` · Family: Frontline staff · Source: docs/roles/museum-guide.md
- Home tiles, in this order (each tile opens its own screen):
  1. My tours today
  2. Scan ticket
  3. Group lists
  4. Exhibit notes
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/museum_guide/home-light/ and portals/museum_guide/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Cultural Performer

- Role key: `cultural_performer` · Family: Frontline staff · Source: docs/roles/cultural-performer.md
- Home tiles, in this order (each tile opens its own screen):
  1. My performances
  2. My shift
  3. Notice board
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/cultural_performer/home-light/ and portals/cultural_performer/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Shop Attendant

- Role key: `shop_attendant` · Family: Frontline staff · Source: docs/roles/shop-attendant.md
- Home tiles, in this order (each tile opens its own screen):
  1. New sale
  2. Scan product
  3. Online orders
  4. My cash-up
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/shop_attendant/home-light/ and portals/shop_attendant/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Store Keeper

- Role key: `store_keeper` · Family: Frontline staff · Source: docs/roles/store-keeper.md
- Home tiles, in this order (each tile opens its own screen):
  1. Requisitions to issue
  2. Deliveries expected today
  3. Low stock
  4. Expiring soon
  5. Count due
  6. Asset issue and return
  7. Uniform and linen issue
  8. Keys out
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/store_keeper/home-light/ and portals/store_keeper/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Casual Worker

- Role key: `casual_worker` · Family: Frontline staff · Source: docs/roles/casual-worker.md
- Home tiles, in this order (each tile opens its own screen):
  1. Clock-in status
  2. My shift
  3. Tasks
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/casual_worker/home-light/ and portals/casual_worker/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Intern / Trainee

- Role key: `intern` · Family: Frontline staff · Source: docs/roles/intern.md
- Home tiles, in this order (each tile opens its own screen):
  1. My training
  2. My supervisor
  3. My tasks
  4. Daily report
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/intern/home-light/ and portals/intern/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Pool Attendant

- Role key: `pool_attendant` · Family: Frontline staff · Source: docs/roles/pool-attendant.md
- Home tiles, in this order (each tile opens its own screen):
  1. Scan pass or wristband
  2. Swimmers now
  3. Cleaning checklist
  4. Report a fault
  5. Panic button
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/pool_attendant/home-light/ and portals/pool_attendant/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Pool Plant Operator

- Role key: `pool_plant_operator` · Family: Frontline staff · Source: docs/roles/pool-plant-operator.md
- Home tiles, in this order (each tile opens its own screen):
  1. Water tests due
  2. Pool plant checks
  3. Report a fault
  4. Scan an asset
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/pool_plant_operator/home-light/ and portals/pool_plant_operator/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Swimming Instructor

- Role key: `swimming_instructor` · Family: Frontline staff · Source: docs/roles/swimming-instructor.md
- Home tiles, in this order (each tile opens its own screen):
  1. My schedule
  2. Swimmers now
  3. Report incident
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/swimming_instructor/home-light/ and portals/swimming_instructor/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Museum Ticket Attendant

- Role key: `museum_attendant` · Family: Frontline staff · Source: docs/roles/museum-attendant.md
- Home tiles, in this order (each tile opens its own screen):
  1. Scan ticket
  2. Tours booked
  3. Take payment
  4. My cash-up
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/museum_attendant/home-light/ and portals/museum_attendant/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Craftsperson / Artisan in Residence

- Role key: `craftsperson` · Family: Frontline staff · Source: docs/roles/craftsperson.md
- Home tiles, in this order (each tile opens its own screen):
  1. My schedule
  2. Artisan balances
  3. Scan product
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/craftsperson/home-light/ and portals/craftsperson/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Bookshop Assistant

- Role key: `bookshop_assistant` · Family: Frontline staff · Source: docs/roles/bookshop-assistant.md
- Home tiles, in this order (each tile opens its own screen):
  1. New sale
  2. Scan product
  3. My cash-up
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/bookshop_assistant/home-light/ and portals/bookshop_assistant/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Switchboard / Call Centre Agent

- Role key: `switchboard_operator` · Family: Frontline staff · Source: docs/roles/switchboard-operator.md
- Home tiles, in this order (each tile opens its own screen):
  1. New order
  2. Guest requests
  3. Chats waiting
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/switchboard_operator/home-light/ and portals/switchboard_operator/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Room Service Attendant

- Role key: `room_service_attendant` · Family: Frontline staff · Source: docs/roles/room-service-attendant.md
- Home tiles, in this order (each tile opens its own screen):
  1. Orders ready to serve
  2. New order
  3. Take payment
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/room_service_attendant/home-light/ and portals/room_service_attendant/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Food Runner

- Role key: `food_runner` · Family: Frontline staff · Source: docs/roles/food-runner.md
- Home tiles, in this order (each tile opens its own screen):
  1. Orders ready to serve
  2. My tables
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/food_runner/home-light/ and portals/food_runner/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Restaurant Host / Hostess

- Role key: `host_hostess` · Family: Frontline staff · Source: docs/roles/host-hostess.md
- Home tiles, in this order (each tile opens its own screen):
  1. Reservations next 2 hours
  2. Table map
  3. Book a table
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/host_hostess/home-light/ and portals/host_hostess/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Buffet Attendant

- Role key: `buffet_attendant` · Family: Frontline staff · Source: docs/roles/buffet-attendant.md
- Home tiles, in this order (each tile opens its own screen):
  1. Scan card or wristband
  2. Production list today
  3. Record waste
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/buffet_attendant/home-light/ and portals/buffet_attendant/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Staff Canteen Attendant

- Role key: `canteen_attendant` · Family: Frontline staff · Source: docs/roles/canteen-attendant.md
- Home tiles, in this order (each tile opens its own screen):
  1. Staff meals count
  2. Staff meals forecast
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/canteen_attendant/home-light/ and portals/canteen_attendant/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Pastry Chef / Baker

- Role key: `pastry_chef` · Family: Frontline staff · Source: docs/roles/pastry-chef.md
- Home tiles, in this order (each tile opens its own screen):
  1. My station tickets
  2. Production list today
  3. Record waste
  4. Mark item out
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/pastry_chef/home-light/ and portals/pastry_chef/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Butcher

- Role key: `butcher` · Family: Frontline staff · Source: docs/roles/butcher.md
- Home tiles, in this order (each tile opens its own screen):
  1. My station tickets
  2. Production list today
  3. Record waste
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/butcher/home-light/ and portals/butcher/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Dishwasher / Kitchen Porter

- Role key: `dishwasher` · Family: Frontline staff · Source: docs/roles/dishwasher.md
- Home tiles, in this order (each tile opens its own screen):
  1. Cleaning checklist
  2. Report a fault
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/dishwasher/home-light/ and portals/dishwasher/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Banquet and Setup Crew

- Role key: `banquet_staff` · Family: Frontline staff · Source: docs/roles/banquet-staff.md
- Home tiles, in this order (each tile opens its own screen):
  1. Run sheet today
  2. Event tasks
  3. Venue calendar
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/banquet_staff/home-light/ and portals/banquet_staff/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Sound and AV Technician

- Role key: `av_technician` · Family: Frontline staff · Source: docs/roles/av-technician.md
- Home tiles, in this order (each tile opens its own screen):
  1. Run sheet today
  2. Event tasks
  3. Scan an asset
  4. Report a fault
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/av_technician/home-light/ and portals/av_technician/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Decorator

- Role key: `decorator` · Family: Frontline staff · Source: docs/roles/decorator.md
- Home tiles, in this order (each tile opens its own screen):
  1. Run sheet today
  2. Event tasks
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/decorator/home-light/ and portals/decorator/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Wristband Desk Attendant

- Role key: `wristband_desk` · Family: Frontline staff · Source: docs/roles/wristband-desk.md
- Home tiles, in this order (each tile opens its own screen):
  1. Wristbands assigned
  2. Scan card or wristband
  3. Guest list check-in
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/wristband_desk/home-light/ and portals/wristband_desk/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Linen Keeper

- Role key: `linen_keeper` · Family: Frontline staff · Source: docs/roles/linen-keeper.md
- Home tiles, in this order (each tile opens its own screen):
  1. Linen counts
  2. Uniform and linen issue
  3. Laundry today
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/linen_keeper/home-light/ and portals/linen_keeper/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Tailor

- Role key: `tailor` · Family: Frontline staff · Source: docs/roles/tailor.md
- Home tiles, in this order (each tile opens its own screen):
  1. Laundry orders
  2. Uniform and linen issue
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/tailor/home-light/ and portals/tailor/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Minibar Attendant

- Role key: `minibar_attendant` · Family: Frontline staff · Source: docs/roles/minibar-attendant.md
- Home tiles, in this order (each tile opens its own screen):
  1. My rooms today
  2. Low stock
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/minibar_attendant/home-light/ and portals/minibar_attendant/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Pest Control Officer

- Role key: `pest_control` · Family: Frontline staff · Source: docs/roles/pest-control.md
- Home tiles, in this order (each tile opens its own screen):
  1. Checklist
  2. Report a fault
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/pest_control/home-light/ and portals/pest_control/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Generator and Power Operator

- Role key: `generator_operator` · Family: Frontline staff · Source: docs/roles/generator-operator.md
- Home tiles, in this order (each tile opens its own screen):
  1. Tank and pump checks
  2. Electrical faults
  3. Fuel record
  4. Scan an asset
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/generator_operator/home-light/ and portals/generator_operator/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Refrigeration and AC Technician

- Role key: `refrigeration_technician` · Family: Frontline staff · Source: docs/roles/refrigeration-technician.md
- Home tiles, in this order (each tile opens its own screen):
  1. My jobs
  2. Planned jobs due
  3. Scan an asset
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/refrigeration_technician/home-light/ and portals/refrigeration_technician/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Painter / Mason

- Role key: `painter_mason` · Family: Frontline staff · Source: docs/roles/painter-mason.md
- Home tiles, in this order (each tile opens its own screen):
  1. My jobs
  2. Report a fault
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/painter_mason/home-light/ and portals/painter_mason/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Mechanic

- Role key: `mechanic` · Family: Frontline staff · Source: docs/roles/mechanic.md
- Home tiles, in this order (each tile opens its own screen):
  1. Vehicle service due
  2. My jobs
  3. Fuel record
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/mechanic/home-light/ and portals/mechanic/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Parking Attendant

- Role key: `parking_attendant` · Family: Frontline staff · Source: docs/roles/parking-attendant.md
- Home tiles, in this order (each tile opens its own screen):
  1. Vehicle log
  2. Visitors inside
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/parking_attendant/home-light/ and portals/parking_attendant/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Night Watchman

- Role key: `night_watchman` · Family: Frontline staff · Source: docs/roles/night-watchman.md
- Home tiles, in this order (each tile opens its own screen):
  1. My patrol route
  2. Scan checkpoint
  3. Report incident
  4. Panic button
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/night_watchman/home-light/ and portals/night_watchman/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### CCTV Operator

- Role key: `cctv_operator` · Family: Frontline staff · Source: docs/roles/cctv-operator.md
- Home tiles, in this order (each tile opens its own screen):
  1. Incidents today
  2. Refused entries
  3. Panic alerts
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/cctv_operator/home-light/ and portals/cctv_operator/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Nurse / First Aider

- Role key: `first_aider` · Family: Frontline staff · Source: docs/roles/first-aider.md
- Home tiles, in this order (each tile opens its own screen):
  1. Report incident
  2. Incidents today
  3. Panic alerts
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/first_aider/home-light/ and portals/first_aider/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Photographer

- Role key: `photographer` · Family: Frontline staff · Source: docs/roles/photographer.md
- Home tiles, in this order (each tile opens its own screen):
  1. Events this week
  2. Tasks
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/photographer/home-light/ and portals/photographer/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Office Assistant / Messenger

- Role key: `office_assistant` · Family: Frontline staff · Source: docs/roles/office-assistant.md
- Home tiles, in this order (each tile opens its own screen):
  1. My tasks today
  2. Notice board
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/office_assistant/home-light/ and portals/office_assistant/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Kids Club Attendant

- Role key: `kids_club_attendant` · Family: Frontline staff · Source: docs/roles/kids-club-attendant.md
- Home tiles, in this order (each tile opens its own screen):
  1. My schedule
  2. Report incident
  3. Panic button
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/kids_club_attendant/home-light/ and portals/kids_club_attendant/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Volunteer

- Role key: `volunteer` · Family: Frontline staff · Source: docs/roles/volunteer.md
- Home tiles, in this order (each tile opens its own screen):
  1. My tasks today
  2. Notice board
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/volunteer/home-light/ and portals/volunteer/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.


---

## Family: Guests and clients

Roles in this family: 3. Copy this section with Part A to get a complete prompt for each role in the family.

Bottom navigation for this family: Home, Food, Bookings, Notice board, Me (the existing guest tabs with Notice board added; the owner rule is that every portal has Notice board).

Family screens (design once per family, in families/guests_and_clients/<screen_slug>-light and -dark):
- Guest tiles are the existing guest app screens (rooms, food, bookings, museum, events, pool, spa, shop, receipts, points). Design only the home tile grid and the Notice board tab here; the rest already exists in the app.
- Company booking screens (book for my company, company bookings list, invoice and statement list with Download).
- Event enquiry and my event screen (status chip, Pay due, Chat with the events team).

Roles:

### Guest / Client

- Role key: `guest` · Family: Guests and clients · Source: docs/roles/guest.md
- Home tiles, in this order (each tile opens its own screen):
  1. Book a room
  2. Order food (delivery, dine-in, takeaway or pre-order)
  3. Book a table
  4. Museum and tours
  5. Events
  6. Pool passes
  7. Spa
  8. Shop
  9. My bookings and orders
  10. Chat with us
  11. My receipts
  12. My points
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/guest/home-light/ and portals/guest/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Corporate Booker

- Role key: `corporate_client` · Family: Guests and clients · Source: docs/roles/corporate-client.md
- Home tiles, in this order (each tile opens its own screen):
  1. Book for my company
  2. Company bookings
  3. Event enquiries
  4. Invoices and statements
  5. Company balance
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/corporate_client/home-light/ and portals/corporate_client/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Event Client / Organiser

- Role key: `event_organiser` · Family: Guests and clients · Source: docs/roles/event-organiser.md
- Home tiles, in this order (each tile opens its own screen):
  1. My event
  2. Run sheet
  3. Guest list and invites
  4. Payments due
  5. Chat with the events team
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/event_organiser/home-light/ and portals/event_organiser/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.


---

## Family: Partners and suppliers

Roles in this family: 5. Copy this section with Part A to get a complete prompt for each role in the family.

Bottom navigation for this family: Home, Tasks, Notice board, Me (four tabs). Partners do not get the staff base tiles.

Family screens (design once per family, in families/partners_and_suppliers/<screen_slug>-light and -dark):
- Job list and job card for contractors (status, Report incident, Mark done).
- Delivery list for suppliers (expected today, delivered, payments due with UGX amounts).
- Rider screens reuse the Delivery screens listed under Frontline staff (Go online, route, proof of delivery).
- Artisan balance and sales list (amounts in UGX, Includes VAT (18%) where a price is shown).
- Run sheet and event tasks for event vendors (same screens as Events under Frontline staff).

Roles:

### Supplier

- Role key: `supplier` · Family: Partners and suppliers · Source: docs/roles/supplier.md
- Home tiles, in this order (each tile opens its own screen):
  1. Deliveries expected today
  2. Payments due
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/supplier/home-light/ and portals/supplier/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Contractor

- Role key: `contractor` · Family: Partners and suppliers · Source: docs/roles/contractor.md
- Home tiles, in this order (each tile opens its own screen):
  1. My jobs
  2. Report incident
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/contractor/home-light/ and portals/contractor/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Event Vendor

- Role key: `event_vendor` · Family: Partners and suppliers · Source: docs/roles/event-vendor.md
- Home tiles, in this order (each tile opens its own screen):
  1. Run sheet today
  2. Event tasks
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/event_vendor/home-light/ and portals/event_vendor/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Artisan / Consignor

- Role key: `artisan_partner` · Family: Partners and suppliers · Source: docs/roles/artisan-partner.md
- Home tiles, in this order (each tile opens its own screen):
  1. Artisan balances
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/artisan_partner/home-light/ and portals/artisan_partner/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.

### Delivery Partner Rider

- Role key: `delivery_partner` · Family: Partners and suppliers · Source: docs/roles/delivery-partner.md
- Home tiles, in this order (each tile opens its own screen):
  1. Go online
  2. My deliveries
  3. Navigate
  4. Proof of delivery
- Status line for each tile: a live value from the API, in Caption (for example "3 open"). Design the empty value as "None today".
- Fifth tab: optional. If the role has a main queue, pick a label of 12 characters or fewer from its first tile (family rule above); otherwise use four tabs.
- Deliverables: portals/delivery_partner/home-light/ and portals/delivery_partner/home-dark/ (code.html and screen.png each), with this role's tile grid. Use the shell and components from Part A.


---

## Part C: Output checks for the design agent

- 121 role home screens, each in light and dark, each with the exact tiles from its role block.
- Every portal has the Notice board tab, and no portal has more than 5 tabs.
- Every portal has Switch to Guest App on Me.
- No colour, size or font outside Part A.
- index.html lists every role with its family and its tiles, light and dark side by side.
