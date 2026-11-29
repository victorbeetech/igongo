/**
 * The guest and rider modules' dependencies for one request (build step 3):
 * CRM, Menus, Food Ordering, Delivery & Riders, Payments and the booking
 * modules (Rooms, Museum, Events, Pool, Shop). Modules meet only through
 * their contracts, wired here:
 *
 *   Food Ordering  -> MenuReader (Menus), DeliveryDesk (Delivery), PromoDesk (Promotions)
 *   Delivery       -> a SourceTracker per source (food: Food Ordering)
 *   both           -> UserNotifier (Notifications), for order and delivery pushes
 *   Payments       -> a Payable from each selling module
 *
 * A module the super admin switched off is left out of the others' view.
 */

import type { DeliveryDesk } from "@igongo/contracts/delivery-riders";
import type { UserNotifier } from "@igongo/contracts/notifications";
import type { PromoDesk } from "@igongo/contracts/promotions-vouchers";
import type { Payable } from "@igongo/contracts/payments";
import type { ModuleSwitchReader, SecretReader } from "@igongo/contracts/super-admin";
import { bookingPayable, type BookingsDeps } from "@igongo/bookings-kit";
import { AppError, type BlobStore, type ChangeContext, type Database } from "@igongo/core";
import { craftsBookshopDeps } from "@igongo/crafts-bookshop";
import { SettingsGuestContentStore, type GuestContentDeps } from "@igongo/guest-content";
import { DrizzleProfileRepository, SettingsCrmStore, type CrmDeps } from "@igongo/crm-guests";
import type { PointsDesk } from "@igongo/contracts/points-rewards";
import { DrizzlePointsStore, pointsDesk as buildPointsDesk, type PointsDeps } from "@igongo/points-rewards";
import { deliveryDesk, DrizzleJobRepository, DrizzleRiderRepository, SettingsDeliveryRulesStore, type DeliveryDeps } from "@igongo/delivery-riders";
import { eventsConferencesDeps } from "@igongo/events-conferences";
import { DrizzleLocationRepository, DrizzleOrderRepository, DrizzleRatingRepository, orderPayable, orderTracker, SettingsRulesStore, type OrderingDeps } from "@igongo/food-ordering";
import { foodPaymentReader } from "./food-payment-reader";
import { DrizzleItemRepository, DrizzleMenuPhotoRepository, menuReader, SettingsMenuStore, type MenuDeps } from "@igongo/menu-catalogue";
import { museumDeps } from "@igongo/museum";
import { DrizzlePaymentRepository, paymentProviders, resendReceiptMailer, SettingsMethodStore, type PaymentsDeps } from "@igongo/payments";
import { DrizzleAccountStore, loginUser } from "@igongo/users-login";
import { eq } from "drizzle-orm";
import { poolDeps } from "@igongo/pool";
import { promoDesk, promotionsVouchersDeps } from "@igongo/promotions-vouchers";
import { calendarSettingsStore, type CalendarDeps } from "@igongo/booking-calendar";
import { roomBookingsDeps } from "@igongo/room-bookings";
import { spaDeps } from "@igongo/spa";
import { DrizzleServiceCatalog, servicesBookingDeps, type ServicesDeps } from "@igongo/services-catalog";
import { tablesDineinDeps } from "@igongo/tables-dinein";
import { venuesEquipmentDeps } from "@igongo/venues-equipment";

/** The booking modules: module key, and how to build its deps. */
export const BOOKING_MODULES = {
  "room-bookings": roomBookingsDeps,
  museum: museumDeps,
  "events-conferences": eventsConferencesDeps,
  pool: poolDeps,
  "crafts-bookshop": craftsBookshopDeps,
  spa: spaDeps,
  services: servicesBookingDeps,
  "venues-equipment": venuesEquipmentDeps,
  "tables-dinein": tablesDineinDeps,
} as const;
export type BookingModuleKey = keyof typeof BOOKING_MODULES;

export class GuestServices {
  constructor(
    private readonly db: Database,
    private readonly change: ChangeContext,
    private readonly modules: ModuleSwitchReader,
    private readonly secrets: SecretReader,
    /** The API's and the web portal's public addresses, for payment callbacks and returns. */
    private readonly urls: { api: string; web: string },
    /** Pushes to people's phones (Notifications). */
    private readonly notify: UserNotifier,
    /** The receipt email's settings: the Resend key (a secret) and the sender address. */
    private readonly receiptMail: { apiKey?: string; from?: string } = {},
    /** The secret that signs booking tickets (TICKET_SIGNING_KEY). Null means ticket checks are off. */
    private readonly ticketKey: string | null = null,
    /** Where menu photos are kept (R2 or memory); null means photo uploads say "not set up". */
    private readonly blobs: BlobStore | null = null,
  ) {}

  /** True when the super admin has [key] on and not in maintenance. Public so the profile stats can skip switched-off modules. */
  async isOn(key: string): Promise<boolean> {
    const s = await this.modules.stateOf(key);
    return s.enabled && !s.maintenance;
  }

  crm(): CrmDeps {
    return { profiles: new DrizzleProfileRepository(this.db), settings: new SettingsCrmStore(this.db), change: this.change };
  }

  menu(): MenuDeps {
    return { items: new DrizzleItemRepository(this.db), photos: new DrizzleMenuPhotoRepository(this.db), blobs: this.blobs, settings: new SettingsMenuStore(this.db), change: this.change };
  }

  /** Guest content (banners, stories, stays, facts, restaurant slides): one settings store. */
  content(): GuestContentDeps {
    return { store: new SettingsGuestContentStore(this.db), change: this.change };
  }

  /** Points rewards: one store for the rules, lots and history. */
  points(): PointsDeps {
    return { store: new DrizzlePointsStore(this.db), change: this.change };
  }

  ordering(): OrderingDeps {
    const m = this.menu();
    return {
      orders: new DrizzleOrderRepository(this.db), locations: new DrizzleLocationRepository(this.db), ratings: new DrizzleRatingRepository(this.db), rules: new SettingsRulesStore(this.db),
      menu: menuReader(m.items, m.settings, this.change.now), delivery: this.deliveryDesk(), promos: this.promoDesk(), points: this.pointsDesk(), notify: this.notify, change: this.change,
    };
  }

  delivery(): DeliveryDeps {
    return {
      jobs: new DrizzleJobRepository(this.db), riders: new DrizzleRiderRepository(this.db), rules: new SettingsDeliveryRulesStore(this.db),
      // Food orders move on with their delivery; other sources (parcels, laundry) live in Delivery only.
      // The tracker's "paid by" comes from the payments module's records of each order.
      trackers: { food: orderTracker(this.ordering(), foodPaymentReader(new DrizzlePaymentRepository(this.db))) }, notify: this.notify, change: this.change,
      // The rider's number is on their staff profile; the tracker's call button uses it.
      riderPhone: async (userId) => (await new DrizzleAccountStore(this.db).get(userId))?.phoneNumber ?? null,
    };
  }

  /** Promotions & Vouchers' codes for checkouts: says "switched off" while that module is off. */
  private promoDesk(): PromoDesk {
    const desk = () => promoDesk(promotionsVouchersDeps(this.db, this.change, null));
    const on = () => this.isOn("promotions-vouchers");
    return {
      check: async (code, context) => {
        if (!(await on())) throw new AppError("module_disabled", "Promo codes are switched off for now.");
        return desk().check(code, context);
      },
      redeem: async (code, recordId) => desk().redeem(code, recordId),
      release: async (code, recordId) => desk().release(code, recordId),
    };
  }

  /**
   * Points rewards as Food Ordering sees it. Spending refuses while the module
   * is off; earning does nothing; giving points back always runs, so no guest
   * loses points because the module was switched off.
   */
  private pointsDesk(): PointsDesk {
    const desk = () => buildPointsDesk(this.points());
    const on = () => this.isOn("points-rewards");
    const off = new AppError("module_disabled", "Points are switched off for now.");
    return {
      valueOf: async (points) => ((await on()) ? desk().valueOf(points) : Promise.reject(off)),
      spend: async (guestId, points, orderRef) => ((await on()) ? desk().spend(guestId, points, orderRef) : Promise.reject(off)),
      earn: async (guestId, amount, orderRef) => ((await on()) ? desk().earn(guestId, amount, orderRef) : 0),
      reverse: (guestId, orderRef) => desk().reverse(guestId, orderRef),
    };
  }

  /** Delivery & Riders as Food Ordering sees it: refuses while the module is off. */
  private deliveryDesk(): DeliveryDesk {
    const desk = () => deliveryDesk(this.delivery());
    const on = async () => {
      if (!(await this.isOn("delivery-riders"))) throw new AppError("module_disabled", "Delivery is switched off for now.");
    };
    return {
      quote: async (zone) => (await on(), desk().quote(zone)),
      open: async (order) => {
        // A ready order still counts when delivery is off; staff hand it over by hand.
        if (await this.isOn("delivery-riders")) await desk().open(order);
      },
    };
  }

  /** The booking calendar's deps: the rooms' booking engine, the settings and the clock. */
  calendar(): CalendarDeps {
    return { booking: this.booking("room-bookings"), settings: calendarSettingsStore(this.db), change: this.change };
  }

  /** One booking module's deps. */
  booking(key: BookingModuleKey): BookingsDeps {
    // The notifier lets the bookings tell the guest about each change (inbox and phones).
    return { ...BOOKING_MODULES[key](this.db, this.change), ticketKey: this.ticketKey, notify: this.notify };
  }

  /** The services catalogue: the super admin's catalogue and the booking deps on the same table. */
  services(): ServicesDeps {
    return { catalogue: { catalog: new DrizzleServiceCatalog(this.db), change: this.change }, booking: this.booking("services") };
  }

  payments(): PaymentsDeps {
    const settings = new SettingsMethodStore(this.db);
    const payables: Record<string, Payable> = { "food-ordering": orderPayable(this.ordering()) };
    for (const key of Object.keys(BOOKING_MODULES) as BookingModuleKey[]) payables[key] = bookingPayable(this.booking(key));
    return {
      payments: new DrizzlePaymentRepository(this.db),
      settings,
      providers: paymentProviders(this.secrets, async () => (await settings.read()).environment),
      payables,
      change: this.change,
      apiBase: this.urls.api,
      webBase: this.urls.web,
      // The receipt email: sent only once RESEND_API_KEY is set (see docs/NEEDS-YOU.md).
      receipts: resendReceiptMailer({
        // The super admin's setting wins; the Worker secret is the default.
        apiKey: async () => (await this.secrets.get("resend.api_key")) ?? this.receiptMail.apiKey ?? null,
        from: async () => (await this.secrets.get("resend.sender")) ?? this.receiptMail.from ?? null,
        emailOf: async (userId) => {
          const [row] = await this.db.select({ email: loginUser.email }).from(loginUser).where(eq(loginUser.id, userId)).limit(1);
          return row?.email ?? null;
        },
      }),
    };
  }
}
