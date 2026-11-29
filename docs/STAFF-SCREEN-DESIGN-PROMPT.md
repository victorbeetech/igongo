# Staff screens: design prompt for the design agent

**Purpose:** one copy-paste prompt for the owner's design agent, to make the images and Tailwind code for every staff-side screen of the Igongo app, light and dark.

**Sources the prompt is built from:**
- [README](../README.md): one app, roles as data, client view idea, code standards.
- [Theme](design/theme.md) and [tokens](../packages/design-tokens/tokens.json): colours, fonts, sizes, shape and spacing.
- [Role homes](ui/screens/role-homes.md) and the role files in [docs/roles](roles/README.md): the home tiles of each role.
- [App wiring](APP-WIRING.md): which staff screens are built and which are not yet.
- [Task list](TASK-LIST.md): the owner's rule that a staff member who wants the guest view uses a separate account (no role switch).

**Open point to confirm with the owner:** the role files and the README still mention a "Switch to client view" tile. The task list (27 Nov, item 4.5) and the app (no client view) say there is no switch. The prompt follows the task list. If the owner wants the switch back, add a Me row for it.

---

## The prompt (copy everything in the block below)

```text
You are designing every staff-side screen of the Igongo app: the Flutter phone app used by the staff of Igongo Country Hotel & Cultural Centre, Biharwe, Mbarara, Uganda. For each screen, produce a Tailwind HTML file and a PNG, in light and dark mode.

APP CONTEXT
- One app for everyone (guests and staff). Each account holds one or more roles, and the app builds each person's home from the tiles of their roles. A person with two roles sees the tiles of both. Design the home as a tile grid that works with 1 tile or 20.
- Users: frontline staff on phones (waiters, receptionists, housekeeping, kitchen, gate, security, pool, spa, stores, maintenance, riders and more), supervisors and managers. They use the phone on shift, often standing, often in bright sun, often in a hurry, sometimes with wet hands.
- Canvas: 390 x 844 phone. 16 px side gutter. No horizontal scrolling. Every screen must still work at 1.5 x text size.
- Phone only. Big reports, charts and admin pages live on the web portal, so the phone shows queues, lists and approvals.

LOOK: ONE LOOK FOR EVERY ROLE
Use these tokens only. Do not pick any other colour, size or font.
Colours (light / dark):
- Igongo red (primary): #B8292F in both modes. Deep red: #8F292A. Red container: #F7E1DF / #5A1616.
- Red text (small red words and links): #B8292F in light. In dark, cream #F6F1EC with a red underline or icon. Red itself never changes.
- Charcoal (secondary): #222323 / cream #F6F1EC.
- Background (cream): #F6F1EC / #1A1210. Surface (cards, sheets): #FFFFFF / #241A17.
- Text: #1C1C1C / #F6F1EC. Muted text: #665C56 / #B3A69F. Border: #E2D9D1 / #3D302B. Outline (field and switch edges): #857A73 / #857670.
- Success (on duty, paid, approved): #256B43 / #6CC08F. Warning (late, pending, low stock): #855600 / #E0B25A. Error (refused, failed, overdue): #B3261E / #FF8A80. Text on error: #FFFFFF / #1A1210. Info: #2F6690 / #8DB9DE.
Type: Lato for everything. Cinzel only for one display moment per app area (splash, welcome title, a big dashboard number). Never Cinzel for normal text.
- Display 26 Cinzel. Headline 20 Lato Bold (screen titles). Title 16 Lato Semibold (card titles, section headers). Subtitle 14 Lato Semibold (list item names). Body 13 Lato. Label 12 Lato Medium (buttons, chips, tabs, form labels). Caption 11 Lato (timestamps, hints). Never below 11.
- Tabular figures for money, counts and times.
Shape and space: corners 6 for small items, 10 for buttons and cards, 16 for sheets. Spacing steps 2, 4, 8, 12, 16, 24, 32.
Tap targets: at least 44 x 44, 48 x 48 where possible.
Icons: one outline icon set, 24 px, with a word next to every action icon.
Logo: only the Igongo logo from the brand kit. The spiral is the loading indicator.
Motion: 120 to 320 ms. Show a still frame for reduced motion.

SHELL (the same on every role)
- Top bar: screen title (Headline). Back arrow only on pages opened from a tab. Bell on the right with an unread dot.
- Bottom bar, four tabs: Home, Tasks, Chat, Me. Labels always visible. Active tab in Igongo red.
- Home: a grid of tiles, two per row, all the same size. Each tile: icon, title on one line, and a status line in Caption (for example "3 open" or "On duty").
- Offline banner at the top of any screen when there is no connection, with the time of the last sync.
- Me: profile card (name, staff number, roles), My card (the staff card), text size, theme (light, dark or phone setting), signed-in devices, sign out. Payslips open only after a PIN or fingerprint.
- Do not design a role switch or a client view. A staff member who wants the guest view uses a separate guest account.

STATES: every data screen needs these, as separate frames when they differ
- Loading: grey skeleton blocks in the shape of the content. Full-page waits use the Igongo spiral.
- Empty: an icon, one short line saying what is empty and why, and one button if an action helps.
- Error: an icon, a plain message, and a Try again button.
- Offline: the banner, plus actions that can wait show "Saved, will sync".
- Denied: "You do not have access to this" with the role name. No data is shown.
- Actions that change data: a confirm dialog for risky actions (void, refund, remove, panic). A toast for success and for failure.

REAL DATA RULES
- Every number, name, price, time and list comes from the live API. Sample text may appear in the mockups only to show the layout. The builder will not hard-code it.
- Money: UGX with thousand separators, for example "UGX 45,000". Prices include VAT (18%). Show "Includes VAT (18%)" where a price is shown. Never add tax on top.
- Long names: at most two lines, then an ellipsis. Never cut a word in half.
- Times: 24-hour clock, Africa/Kampala time.

SCREENS BY ROLE FAMILY
Each family lists its home tiles (the entry points), then the screens behind them. Design one home per family, with the tiles filled, and every screen listed.

1. EVERY STAFF MEMBER (base role, every account)
Home tiles: Clock-in status, My shift today, My tasks, Notice board, My leave balance, My payslips, Report a fault, Panic button.
Screens: Clock in (tap card, scan QR or use the phone at a station; photo and location; result: welcome, late or refused, with the reason), My attendance (days, hours, late arrivals, overtime, request a correction), My shifts, My leave (balance and request), My pay (behind PIN or fingerprint), My meals, Notice board, Chat, Tasks, Report a fault (photo, place, urgency), Panic button (press and hold to confirm), SOPs and knowledge base.

2. FRONT OFFICE AND GUEST CONTACT
Receptionist tiles: Arrivals today, Guest requests, WhatsApp chats, New client account, Take payment, Lost and found.
Concierge agent: Chats waiting, My open chats, Guest requests, Send payment link.
Porter: Requests assigned to me, Arrivals today, Lost and found.
Switchboard: calls and phone orders, messages. Front office manager and guest relations officer: complaints, VIPs, feedback, open guest requests.
Screens: arrivals list, booking check-in (scan the QR ticket), WhatsApp chat thread with hand-off to a person, guest request card, take payment with receipt sent or printed.

3. HOUSEKEEPING AND LAUNDRY
Room attendant tiles: My rooms today, Guest requests for my rooms, Report a fault, Found an item.
Housekeeping supervisor: Rooms to inspect, Attendant progress, Guest requests, Out-of-order rooms.
Cleaner: My cleaning round, Checklist, Report a fault.
Laundry attendant: Laundry orders, Linen counts, Ready for return.
Screens: room status (clean, dirty, inspected, out of order), each with an icon and a word as well as colour; room card; checklist; linen count.

4. KITCHEN
Chef: My station tickets, Pre-orders due, Mark item out, Record waste.
Cook: Tickets now, Production list today, Staff meals count.
Executive chef and sous chef: Kitchen tickets now, Pre-orders due in the next 2 hours, Buffet and event production today, Staff meals forecast, Items out today, Waste today, Kitchen inspection.
Kitchen steward: Cleaning checklist, Report a fault.
Screens: kitchen ticket board (large text, 14 px body minimum, a timer per ticket, station name, tap to start and to mark ready), production list, waste entry, out-of-stock toggle.

5. RESTAURANT, BAR AND CAFE
Waiter: My tables, New order, Orders ready to serve, Call waiter alerts, Take payment, My cash-up.
Restaurant supervisor: Table map, Orders waiting, Bills asked, Waiters on shift, Reservations next 2 hours.
Host or hostess: Reservations next 2 hours, Table map, Book a table.
Bartender and barista: Bar or coffee tickets, New order, Take payment, My cash-up.
Cashier: Take payment, Open bills, Receipts today, Open shift, My cash-up.
Room service attendant and food runner: Orders to deliver, Delivered today.
Screens: table map, new order (categories, item with add-ons and a note, table or room, send to kitchen), take payment (cash, mobile money, card), open bill, receipt sent or printed, cash-up.

6. DELIVERY AND TRANSPORT
Delivery rider: Go online, My deliveries, Navigate, Proof of delivery, Cash collected, My earnings.
Dispatcher: Orders ready for pickup, Live rider map, Late deliveries, Riders online.
Driver: My trips today, Start trip, Fuel record, Report a vehicle fault.
Screens: a large Go online switch, route card with Navigate, proof of delivery (photo and the receiver's name), trip log.

7. GATE AND SECURITY
Gatekeeper: Scan card or wristband, Register visitor, Visitors inside, Vehicle log, Expected arrivals.
Security guard: My patrol route, Scan checkpoint, Scan card or wristband, Report incident, Panic button.
Security supervisor: Guards on shift, Patrol progress, Visitors inside, Incidents today, Refused entries.
Night watchman, CCTV operator, parking attendant: the same scan, incident and visitor screens.
Screens: scan screen with a clear frame. Result banner: green "Welcome", amber "Check", red "Refused" with the reason. Each result has words, not colour alone.

8. POOL, SPA, MUSEUM AND SHOP
Lifeguard: Swimmers now, Scan pass or wristband, Water test, Report incident, Panic button.
Pool attendant: Scan pass or wristband, Swimmers now, Cleaning checklist, Report a fault, Panic button.
Pool plant operator: pumps and filters, water tests, plant checks. Swimming instructor: lesson register.
Spa therapist: My appointments today, Guest health notes, My schedule.
Museum guide: My tours today, Scan ticket, Group lists, Exhibit notes. Museum ticket attendant: sell and scan.
Shop attendant and bookshop assistant: New sale, Scan product, Online orders, My cash-up. Craftsperson: my workshops, orders.

9. STORES AND MAINTENANCE
Store keeper: Requisitions to issue, Deliveries expected today, Low stock, Expiring soon, Count due, Asset issue and return, Uniform and linen issue, Keys out.
General maintenance technician and each trade (electrician, plumber, water technician, generator operator, refrigeration technician, mechanic, carpenter, painter and mason, groundskeeper): My jobs, Open faults, Planned jobs due, Scan an asset.
Screens: asset scan (QR tag, asset card, report a fault, sign out and in), job card (status, photos, parts used), issue slip.

10. EVENTS AND WRISTBANDS
Events coordinator: My events, Run sheet today, Guest list check-in, Wristband scans, Event tasks.
Wristband desk attendant: Wristbands assigned, Scan card or wristband, Guest list check-in.
Banquet crew, AV technician, decorator: My setup tasks, Run sheet.
Screens: guest list check-in (large in and out counts), wristband link and collect, run sheet.

11. STAFF MEALS
Staff canteen attendant: Staff meals count, Staff meals forecast. Screen: meal claim by card tap, with the result (served, already claimed today).

12. HR AND FINANCE (phone queues)
HR officer: New staff to enrol, Documents expiring, Leave requests, Attendance corrections, Card requests.
Payroll officer: Pay run status, Approved hours to import, Advances to pay, Statement requests.
Accountant: receipts, invoices, petty cash claims.
Screens: approval queue, request detail with approve and decline, enrol-staff entry by 10-digit ID.

13. MANAGERS AND LEADERSHIP (phone home only)
General manager: GM daily dashboard, Approvals waiting for me, Staff on duty and late today, Today's sales by outlet, Today's arrivals, events and pre-orders, Open complaints, Open faults, Department reports.
Restaurant and F&B manager: Sales today by outlet, Orders and pre-orders now, Table reservations today, Late orders, Staff on duty, Guest ratings, Daily report to sign.
Other managers (executive housekeeper, pool supervisor, spa manager, security manager, maintenance manager, events manager, museum manager, sales and marketing manager, HR manager, finance manager, IT manager, delivery manager): 6 to 8 tiles each, with approvals and the open queue of their area.

14. INTERNS, CASUAL WORKERS AND VOLUNTEERS
Only the tiles of their role: Clock-in status, My shift, My tasks, My training, My supervisor, Daily report.

DELIVERABLES
For every screen, two versions at 390 x 844: light and dark.
- Folder per screen: staff-screens/<family>/<screen_slug>-light/ and staff-screens/<family>/<screen_slug>-dark/
- In each folder: code.html (one file, Tailwind via the CDN, with the tokens above in the Tailwind config as colours and font families, and no hex colour anywhere else) and screen.png (390 x 844).
- File and folder names: lowercase with underscores, like the guest set (for example waiter_my_tables-light).
- One index.html that shows every screen in a grid, light and dark side by side, with the family and the screen name.
- For each family, a short table: screen name, what it contains, the live data it reads, the action it triggers, and the states it shows.

RULES
- Reuse one component set: top bar, tab bar, tile, list row, card, status chip, button (primary, secondary, danger), scan frame, toast, confirm dialog, loading, empty and error blocks. Do not draw a one-off where a component works.
- Every list works for 1 item or 100 items.
- Do not invent roles or screens beyond this list. If one is missing, mark it "NEW: reason" in the index.
- Text and icons meet WCAG AA contrast in both modes.
- Every button says what it does in words ("Take payment", "Send to kitchen", "Mark ready"), never only an icon.
- Errors always show an icon and words, never colour alone.
- Do not add a logo, a colour, a font size or a font that is not in this prompt.
```

---

## Notes for the team

- The prompt's token values come from [docs/design/theme.md](design/theme.md) (version 0.4). If `tokens.json` changes, update the prompt to match.
- Phone size 390 x 844 comes from the project brief. The repo docs do not state it, so confirm it against the owner's design file if it differs.
- Managers' large reports are on the web portal and are out of scope here, as the app wiring table says.
