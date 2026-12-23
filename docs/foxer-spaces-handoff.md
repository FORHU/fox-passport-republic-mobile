# Foxer spaces redesign: handoff

Design: Paul. Canvas "FoxPassport: Home with reels", page **Foxer spaces** and page **Full flow** section 7b (profiles): https://claude.ai/artifact/CFyK2qrHtRP2TrfRumf2oG
Epic: FORHU/fox-passport-republic-mobile#751. One PR into `staging` per section issue.

Read `HANDOFF.md` (tokens, type, shared widgets) first. This file only adds the Foxer screens.

## What exists, what changes

The spaces already work: routes (`/space/venue`, `/space/event`, `/space/gear`, `/space/services`), data, requests, bids, earnings and first-time tours. `SpaceLayout` already uses the icon-only floating `FoxBottomNav`. This is a restyle and re-layout of the pages, not new features.

Most pages in `lib/features/spaces/presentation/` still use legacy `AppColors`. Move them to `context.fox`, `AppTypography` and `lib/shared/widgets/fox/`. Keep controllers, repositories, routes, `tourTarget` and `spaceTourId` as they are.

## Rules on every screen

- One coral main button per screen; the rest outlined or chips.
- Status is a chip with text (Live, In review, Draft, Declined, Waiting), never colour alone.
- Touch targets 44 px or more. Text through `lib/l10n`. Loading, empty and error states.
- Role tints come from `FoxColors` (`roleVenue`, `roleEvent`, `roleProvider`).
- Keep `large_text_layout_test` passing at 360 wide and 1.3x text.
- **No tiers.** Foxers have no level or rank, so "Gold Mayor" style chips in the mockups are not built.
- **Real data only.** Leave out any figure the API does not return (monthly commission, sales, "events held"); tracked in fox-passport-republic-api#870.
- The mockup people, prices and counts are sample data.

## Business rules the screens show (do not change)

- Gear and Services are two spaces on one Provider shell (`ProviderKind`) and share pages.
- A supplier answers a package request within 3 days.
- The Mayor sets the venue price; the Event Owner sets commission.
- An Event Foxer can submit a package only after every required supplier accepts; a declined supplier can be swapped.
- Open slots and bids exist for gear and for services (`OpenSlot.isGear`).

## Sections and where the code is

| Section | Boards | Main files |
|---|---|---|
| Shared pieces | all | `space_home_widgets.dart`, `overview_header.dart`, `space_top_actions.dart`, `listing_card.dart`, `listing_status.dart`, `listing_filters.dart`, `more_row.dart`, `more_layout.dart`, `first_steps_card.dart`, `earnings_card.dart` |
| Venue | Dashboard, Venues, Request, Calendar | `venue_overview_page.dart`, `venues_page.dart`, `venue_requests_page.dart`, `venue_calendar_page.dart`, `booking_decline_sheet.dart` |
| Event | Dashboard, Events, One package, Bids, Earnings | `event_overview_page.dart`, `events_page.dart`, `package_status_page.dart`, `event_bids_page.dart`, `earnings_page.dart` |
| Provider shell and Gear | Dashboard, Listings, Request, Add gear | `provider_overview_page.dart`, `provider_listings_page.dart`, `listing_studio_page.dart` |
| Services | Dashboard, Listings, Request, Open slots, Add service | `open_slots_page.dart`, `coverage_area_choice.dart` |
| Profiles | 7b: Venue, Provider, Event, each as Citizens see it and your own | `features/foxer/presentation/pages/foxer_profile_page.dart` |

`earnings_page.dart`, the calendar and the request cards are shared by every space: check the others after changing them.

## Pause switch (Listings)

Approved listings only. Services move between `available` and `paused`; gear between `available` and `archived` (gear has no paused status). Turning off asks for confirmation and says Event Foxers using the item are told. A failed call puts the switch back and shows the error.

## Profiles

- Tinted cover, avatar drawn above the cover, role chips, stats (followers, following, completed bookings), listings, rating and reviews.
- Others see Follow and Message. Keep Match me, report, block and sample-row handling.
- Your own: Edit profile, Share profile, drafts and in-review items, and one dark `InkCard` per space you hold (two for a Provider).
- Features may not import each other: pass the owner's listings and space links in from `app_routes.dart`, as `reviewsOf` already is.

## Not mocked up

The More tab, the Calendar and Earnings tabs for Gear and Services (they use the shared pages), the venue and event studios, partners, team, promotions, check-in and the Organizer space. They keep their current content.
