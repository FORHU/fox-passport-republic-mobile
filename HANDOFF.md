# HANDOFF: FoxPassport mobile redesign ("Night out")

For: Claude Code (Sonnet 5.5), working in `fox-passport-republic-mobile`.
From: Paul (design), 10 Dec 2026.

This document is the implementation brief for the redesign mocked up in the Claude Design canvas **"FoxPassport: Home with reels"**, page **Full flow**:
https://claude.ai/artifact/CFyK2qrHtRP2TrfRumf2oG

Work in this order, one pull request per phase:

| Phase | What | Canvas section |
|---|---|---|
| 0 | Global design tokens: Night out palette, type, radii, elevation, shared components | 0 (Palettes) |
| 1 | Bottom navigation redesign | every screen |
| 2 | Home tab: browse, search, area, map, notifications, wallet | 1 |
| 3 | Watch a video: player, comments, share | 2 |
| 4 | Join an event | 3 |
| 5 | Republic tab | 4 |
| 6 | Bookings tab, including in-app directions | 5 |
| 7 | Messages tab | 6 |
| 8 | Passport tab (profile) | 7 |
| 9 | Passport by user type (Foxer roles, Coordinator, space switcher) | 7b |

Out of scope for now: Section 8 "Host your own event" (`FlowCreate`, `FlowSent`), the other palettes in Section 0, a dark-mode toggle, and the Investor / Partner role (it lives in the Partners app).

---

## How to use this document

- **Read `CLAUDE.md` first.** Its conventions still apply: clean architecture per feature (`lib/features/<name>/{data,domain,presentation}`), Riverpod controllers, `fpdart` `Either`, `go_router`, all user-facing strings through `lib/l10n`, colours and text styles only through theme tokens, and every PR ends with `flutter analyze` clean and `flutter test` passing.
- **This is a visual and structural redesign, not a rewrite.** Keep existing repositories, controllers, API calls, realtime sockets and route names unless a section below says otherwise. Each section lists the existing files that most likely own the screen. Confirm by reading the code before editing.
- **Mockup boards are 390 × 844 logical pixels.** A pixel in the mockup is a Flutter logical pixel. Sizes in this document come from the mockup source.
- **Board file names** (for example `FlowHome`) are the artboard names on the canvas. Open the canvas link to see each one; most are clickable.
- **Sample data in the mockups is sample data.** Names (Aya, Jules, Marco, Kai), prices, counts and places are placeholders. Wire real data from the existing providers.
- **Keep behaviours from the feature inventories.** Where the code already does something the mockup doesn't show (states, toasts, realtime updates, sign-in gates), keep it and restyle it.
- **When the mockup and this document disagree,** this document wins. When something is genuinely unclear, list it under "Open questions" in the PR description rather than guessing silently.

### Docs to update in Phase 0

The redesign replaces the current dark, lime look. Update these in the Phase 0 PR so future sessions are not sent back to the old design:

1. `CLAUDE.md`, "Design" section: say that `HANDOFF.md` (this file) and the Night out tokens are the source of truth for colour, and that the dark/lime rules are superseded.
2. `docs/mobile-design.md` §2 (Tokens) and the "no shadows, no gradients" rule: replace them with the tables in Phase 0, or add a note at the top pointing here.
3. `docs/CITIZEN_CORE_PORT_PLAN.md`, milestone 11: the bottom bar is **Home · Republic · Bookings · Messages · Passport**, not Home · Search · Bookings · Messages · Passport. Search moves into the Home header and the Map becomes a floating button on Home (see Phase 1).

---

## Phase 0: Global design tokens

### 0.1 Approach

Today `lib/theme/tokens/colors.dart` (`AppColors`) is a set of `static const` dark colours used in roughly 2,500 places, and `AppTheme` only builds `AppTheme.dark`.

Do this:

1. **Add a `FoxColors` `ThemeExtension`** in `lib/theme/tokens/fox_colors.dart` with every token below, a `light` and a `dark` instance, and `copyWith` / `lerp`.
2. **Add `context.fox`** (an extension on `BuildContext`, next to the existing `context.l10n` helpers in `lib/core/utils/context_extensions.dart`) returning `Theme.of(context).extension<FoxColors>()!`.
3. **Build `AppTheme.light`** from `FoxColors.light`, and keep `AppTheme.dark` building from `FoxColors.dark`. `MaterialApp` uses `themeMode: ThemeMode.light` for now. The mockups are all light mode.
4. **Re-point the legacy `AppColors` constants to Night out light values** (mapping in 0.4). This flips every screen that hasn't been migrated yet to a legible light look in one step, instead of leaving dark screens inside a light app.
5. **New and redesigned code uses `context.fox.*` only.** Don't add new `AppColors` call sites. Remove `AppColors` once nothing uses it (not part of this phase).

Sweep after re-pointing: search for widgets that put `AppColors.textPrimary` (now dark ink) on top of photos or video, and for `Colors.white` / `Colors.black` literals. On media, text must stay white: use `fox.onMedia`.

### 0.2 Night out: core tokens

| Token | Light | Dark | Use |
|---|---|---|---|
| `primary` | `#FF5A5F` | `#FF6B70` | Brand coral: fills that carry no text (progress, active dots, map pin) |
| `primaryStrong` | `#D1323F` | `#FF7A7F` | Primary buttons, active tab icon, links, prices you act on |
| `onPrimary` | `#FFFFFF` | `#1B1740` | Text and icons on `primaryStrong` |
| `primarySoft` | `#FFECEC` | `#3A1C2A` | Selected chip fill, soft highlight, picked reaction |
| `primaryText` | `#A8222D` | `#FFB3B5` | Text on `primarySoft`; hashtags and @mentions |
| `ink` | `#1B1740` | `#F4F2FF` | Main text; dark "feature" cards (booking banner, Foxer score card, reaction picker) |
| `muted` | `#5E5A7A` | `#B7B3D6` | Secondary text, inactive icons and tabs |
| `line` | `#E6E3F5` | `#2E2A5A` | Hairlines, card borders, dividers |
| `ground` | `#F7F6FF` | `#110E2B` | Page background |
| `surface` | `#FFFFFF` | `#1B1740` | Cards, sheets, the bottom bar, inputs |
| `social` | `#FFC93C` | `#FFC93C` | Social/gold accents (featured, tokens). **Never white text on it.** |
| `socialText` | `#7A5600` | `#FFD76B` | Text on gold tints |
| `success` | `#2BB673` | `#3DD68C` | Online dot, "light traffic" dot |
| `successSoft` | `#E2F6EC` | `#0F3325` | "Coming", "Live", "Draft restored", Provider role chip |
| `successText` | `#137A4A` | `#7FE8B4` | Text on `successSoft`; ETA |
| `location` | `#2F6FEB` | `#5B8CFF` | You-are-here dot, verified tick, Venue role |

Contrast is checked: every text token passes 4.5:1 on its intended background, and `onPrimary` on `primaryStrong` passes in both modes.

### 0.3 Extended tokens (light values from the mockups)

The mockups only define these for light mode. In `FoxColors.dark`, use the dark value given; where it says "derive", use the core dark token named.

| Group | Token | Light | Dark |
|---|---|---|---|
| Surfaces | `chip` (neutral chip, segmented control track) | `#EEEDF5` | derive: `line` |
| | `sunken` (disabled, locked tile) | `#F4F3F8` | derive: `ground` |
| | `lineStrong` (outlined controls) | `#D5D2EA` | `#3A3670` |
| | `inputBorder` (text field edge, 3:1) | `#8C88A6` | `#7D79A3` |
| | `faint` (placeholder, "or" divider) | `#8C88A6` | `#7D79A3` |
| Danger | `danger` (Delete, Block, End, Decline text) | `#B42318` | `#FF8A80` |
| Media | `mediaBg` (behind letterboxed video) | `#110E2B` | `#110E2B` |
| | `onMedia` (text and icons on video) | `#FFFFFF` | `#FFFFFF` |
| | `mediaScrim` (bottom fade on video) | `#110E2B` at 85% → 0 | same |
| | `glassOnMedia` (buttons on video) | `#110E2B` at 45%, border white 25% | same |
| Scrims | `scrim` (behind sheets) | `#110E2B` at 55% | `#000000` at 60% |
| | `scrimLight` (behind popovers and menus) | `#110E2B` at 25–30% | `#000000` at 40% |
| | `scrimFocus` (reaction and long-press modes) | `#110E2B` at 45% | `#000000` at 55% |
| Gold (stamps, tokens) | `gold` | `#E9B949` | `#E9B949` |
| | `goldSoft` | `#FFF8E1` | `#3A2E0A` |
| | `goldLine` (stamp tile border) | `#F1E2B3` | `#5A4A1A` |
| Map | `mapLand` | `#F0EFFA` | `#1A1738` |
| | `mapPark` | `#DDF3E6` | `#12301F` |
| | `mapWater` | `#D6E4FF` | `#14244A` |
| | `mapBuilding` | `#E6E3F5` | `#25214A` |
| | `mapRoad` / `mapRoadEdge` | `#FFFFFF` / `#DCD9EE` | `#2E2A5A` / `#3A3670` |
| | `route` | = `primaryStrong` | = `primaryStrong` |

**Role chips** (a role name on a profile, post author or inbox row). Each is a pair: background, then text/icon.

| Role | Background | Foreground |
|---|---|---|
| Citizen | `#EEEDF5` | `#5E5A7A` |
| Venue Foxer, "Venue inbox" | `#E8F0FE` | `#1F4FBF` |
| Provider Foxer | `#E2F6EC` | `#137A4A` |
| Event Foxer, "Event inbox" | `#FFECEC` | `#A8222D` |
| Coordinator | `#F1EEFF` | `#5B47C9` |
| Partner Foxer | `#FFF8E1` | `#7A5600` |

**Status chips:** Live = `successSoft`/`successText`; Pending review = `goldSoft`/`socialText`; Draft = `chip`/`muted`; Cancelled = `chip`/`muted`; Attended = `successSoft`/`successText`.

**Badge rarity** (Passport Badges tab): Legendary = gold pair; Epic = `primarySoft`/`primaryText`; Rare = `#E8F0FE`/`#1F4FBF`; Common = `#EEEDF5`/`#5E5A7A`; Locked = `#F4F3F8`/`#8C88A6`.

### 0.4 Re-pointing legacy `AppColors` (step 4 above)

| `AppColors.` | New value |
|---|---|
| `canvas` | `ground` `#F7F6FF` |
| `surface` | `surface` `#FFFFFF` |
| `surfaceRaised` | `chip` `#EEEDF5` |
| `border` | `line` `#E6E3F5` |
| `borderStrong` | `lineStrong` `#D5D2EA` |
| `inputBorder` | `#8C88A6` |
| `accent` | `primaryStrong` `#D1323F` |
| `accentPressed` | `#B82935` |
| `onAccent` | `#FFFFFF` |
| `accentTintBg` / `accentTintBorder` | `#FFECEC` / `#F7C9CC` |
| `textPrimary` | `ink` `#1B1740` |
| `textSecondary`, `textMuted` | `muted` `#5E5A7A` |
| `textFaint` | `#8C88A6` |
| `error` | `#B42318` |
| `success` | `#137A4A` |
| `warning` | `#B54708` |
| `lightSurface` / `onLightSurface` | `#FFFFFF` / `#1B1740` |
| `scrim` | `#110E2B` at 55% |
| `shadow` | `#1B1740` at 18% |
| `stampInk` | keep `#D6246E` (the stamp artwork) |
| `role*`, `rarity*` | the foreground colour of the matching pair in 0.3 |

Update the comments in `colors.dart`: they currently describe the old dark, lime design.

### 0.5 Typography

The fonts don't change (`google_fonts`, already in `AppTypography`). The scale used in the mockups:

| Style | Font | Size / weight | Where |
|---|---|---|---|
| `screenTitle` | Space Grotesk | 24 / 700 | "Messages", "Republic", "Rewards", "Bookings" |
| `sheetTitle` | Space Grotesk | 18–19 / 700 | "New message", "Switch space" |
| `sectionTitle` | Space Grotesk | 15–17 / 700 | "Getting there", "Reels" |
| `cardTitle` | Space Grotesk | 14–16 / 700 | Names, event titles, list rows |
| `button` | Space Grotesk | 13.5–16 / 700 | All buttons and chips |
| `bigNumber` | Space Grotesk | 24–34 / 700, height 1.1 | ETA, token balance, rating |
| `body` | Plus Jakarta Sans | 14 / 500, height 1.45 | Body, bubbles, post text (post text 14.5) |
| `caption` | Plus Jakarta Sans | 12–12.5 / 500 | Meta lines, subtitles |
| `eyebrow` | Space Mono | **11** / 700, uppercase, letter-spacing 1.3 | "PINNED", "ABOUT THIS BOOKING", "02" |
| `avatarInitial` | Archivo | 900, 40% of avatar size | Avatar letters |

The mockups draw eyebrows at 10 px. Ship them at 11: the existing rule "nothing below 11" stays.

### 0.6 Shape, spacing, elevation

**Radii** (`AppRadius`): add `xs = 10` (small buttons inside cards), `tile = 14` (stamp and badge tiles, segmented control), `section = 22` (booking sections, map cards). Keep `sm 12`, `md 16`, `lg 20`, `xl 28` (sheets), `pill 999`. Chat bubbles use 18 with the tail corner at 6.

**Spacing:** page gutter 16; feed gutter 12; gaps 4 / 6 / 8 / 10 / 12 / 16. Scrolling content under the floating bar ends with **120** of bottom padding (`FoxBottomNav.overlap`, see Phase 1).

**Elevation:** shadows come back (this reverses the old "flat, no shadows" rule). Put them in `AppEffects` and delete the empty lists:

| Token | Shadow | Where |
|---|---|---|
| `navShadow` | 0, 10, blur 30, `#000000` 18% | Bottom bar |
| `floatShadow` | 0, 6, blur 16, `#1B1740` 18% | Round buttons on maps, Map button, from/to card |
| `sheetShadow` | 0, −10, blur 30, `#1B1740` 12% | Bottom sheets over maps |
| `popoverShadow` | 0, 14, blur 34, `#110E2B` 30% (45% for dark pills) | Menus, reaction pickers |
| `pillShadow` | 0, 8, blur 20, `#1B1740` 25% | "↑ 4 new posts" pill |

**Touch targets:** icon buttons draw at 36–44 but the tap area is always at least 44 × 44, and 48 in the bottom bar.

### 0.7 Shared components to build in Phase 0

Put generic ones in `lib/theme/components/` or `lib/shared/widgets/`, all reading `context.fox`. Build each with a widget test. Every later phase reuses them.

| Component | Spec |
|---|---|
| `FoxIconButton` | Round, 40 (header) or 44, `surface` fill, 1 px `line` border, icon 18–20 in `ink`. Variants: `filledPrimary` (`primaryStrong` fill, white icon: the red **+** / compose button), `onMedia` (`glassOnMedia`), `floating` (no border, `floatShadow`). |
| `FoxButton` | Heights 40 / 44 / 48 / 52–54. Primary (`primaryStrong`, white), secondary (`surface`, 1 px `line`, `ink`), danger (`danger` fill, or `danger` text on outline for Decline). Shape: pill (999) for main page actions; 12 for paired buttons inside cards. |
| `FoxChip` | Filter chip, height 34–36, pill. Off: `surface`, `line` border, `ink`. On: either **ink fill + white text** (Messages filters, Republic sort) or **`primarySoft` + `primaryText` + `#F7C9CC` border** (Republic sections, mode tabs). Optional count badge (`primaryStrong`, 18 high). |
| `RoleChip`, `StatusChip` | Pill, padding 3 × 9, Space Grotesk 700 11, colours from 0.3. Role chips for Foxer roles carry a small star icon. |
| `FoxAvatar` | Round (people) or square, radius 14 (venue and event inboxes). Sizes 24–88. Optional online dot (`success`, 14, 2.5 px ring in the page colour), optional accent ring (3 px page colour + 3 px `primary`) for your own Passport. Photo, else initial in Archivo 900, else a group icon. |
| `VerifiedTick` | Filled badge-check in `location`, 15–18. |
| `FoxSheet` | Bottom sheet: `surface`, top radius 28, drag handle 44 × 5 in `line`, padding 16 sides, 28 bottom, scrim `scrim`. Used everywhere a sheet appears. |
| `FoxPopoverMenu` | `surface`, radius 16–18, `popoverShadow`, rows 48–54 high with optional leading icon circle (36, `ground`). |
| `EyebrowLabel` | Space Mono caps, `muted`, used as list section labels. |
| `UnderlineTabBar` | Equal-width tabs, 48 high, active `ink` text with 2 px `ink` underline, inactive `muted`, 1 px `line` under the bar. Sticky under profile headers. |
| `SegmentedControl` | Track `chip`, radius 14, 4 padding; selected segment `surface` with a soft shadow. |
| `ReactionPicker` | Dark pill (`ink`, border white 12%, `popoverShadow` 45%), padding 6 × 8, emoji slots 44. The emoji under the finger rises: 56 circle in `primarySoft`, 3 px `ink` ring, label chip above it. A 14 px rotated-square caret points at the source. Two sets: Republic (👍 ❤️ 😂 😮 😢 😡) and chat (👍 ❤️ 😂 🎉 🙏). |
| `VideoTile` | 9:16 tile. See Phase 2. |
| `StampTile` | Fox-shaped stamp: `goldSoft` fill, dashed `gold` outline, area code (Space Grotesk 700) and date (Space Mono) in `socialText`, on a `surface` card with `goldLine` border; place and event name below. |
| `InkCard` | Dark feature card: `ink` fill, white text, `#C9C6E3` for secondary text, radius 16–20. Used for the booking banner in chat, Foxer score card, wallet balance, turn instruction. |

Icons: the mockups use **filled** 24 px icons. Use Material's filled/rounded icons (`Icons.home_rounded`, `Icons.chat_bubble_rounded`, `Icons.person_rounded`, …). Only bundle SVGs (exported from the board source) if an icon has no close Material match.

**Phase 0 is done when:** `FoxColors`, `AppTheme.light`, the re-pointed `AppColors`, the updated typography/radius/effects tokens and the components above exist with tests. The app runs in light mode, every existing screen is legible (spot-check Home, Republic, Tickets, Messages, Passport, a role space and the auth screens), and the docs listed earlier are updated.

---

## Phase 1: Bottom navigation

Files: `lib/shared/widgets/animated_bottom_navigation.dart`, `lib/shared/widgets/main_layout.dart`. The shell routes in `lib/routes/app_routes.dart` already have the right five branches in the right order, so **don't change routes**.

### Spec

- **Floating pill:** inset 16 left, right and bottom (above the safe-area inset), height 64, radius 999, `surface` fill, 1 px `line` border, `navShadow`.
- **Five equal cells, icons only. Remove the text labels.** Every cell keeps its label as `Semantics`/tooltip text (existing l10n strings), so screen readers still announce "Home", "Republic", and so on.
- **Icons are filled**, 24 px, in this order:

| # | Tab | Icon | Route |
|---|---|---|---|
| 1 | Home | house (filled) | `RouteNames.home` |
| 2 | Republic | two speech bubbles (filled) | `RouteNames.republic` |
| 3 | Bookings | calendar (filled) | `RouteNames.tickets` |
| 4 | Messages | one speech bubble (filled) | `RouteNames.messages` |
| 5 | Passport | **person silhouette** (filled) | `RouteNames.passport` |

- **Passport icon:** the Passport tab shows a person icon, **not** the avatar initial or photo the current bar uses. Drop `avatarInitial` / `avatarImageUrl` from this destination.
- **Active tab:** icon in `primaryStrong`, selected semantics. **Inactive tabs:** `muted`. No pill or background behind the active icon. Keep a short colour cross-fade (≤150 ms).
- **Badges:** keep the existing count badges (Bookings "needs you", Messages unread). Draw them at the icon's top-right as a `primaryStrong` pill with white Space Grotesk 700 10.5 text, min 18 × 18, with a 2 px `surface` ring.
- **Content padding:** content scrolls under the bar. Export `FoxBottomNav.overlap = 120` and use it as the bottom padding of every tab's scroll view, so the last item clears the bar. `Scaffold` should `extendBody: true`.
- **Where the bar shows:** only on the five tab roots and their in-tab pages. Full-screen pushed routes hide it: video player, chat, directions/navigation, composer, any sheet's full-screen version. These are already pushed above the shell in most cases; check each new route you add.
- **Keep** the tour keys (`itemKeys`), the realtime watchers and the reward and tour logic in `MainLayout` untouched.
- Role spaces (`SpaceLayout` and the provider/venue/event/organizer shells) have their own bars. Out of scope for this phase, but build `FoxBottomNav` so they can switch to it later (it takes a list of items and a current index).

**Phase 1 is done when:** a widget test pumps `MainLayout` with a fake shell and checks five destinations with the right semantics labels, no visible text labels, the active colour, and badges rendering. Manually, each tab's last list item scrolls clear of the bar.

---

## Phase 2: Home tab (canvas section 1)

Boards: `FlowHome`, `FlowHomeFull` (the whole scrolling page), `FlowSearch`, `FlowArea`, `FlowAreaPin`, `FlowMap`, `FlowMapPin`, `FlowNotifs`, `FlowWallet`.
Likely code: `lib/features/home/presentation/pages/home_page.dart` and its `widgets/`, `features/search`, `features/notifications`, `lib/shared/location/area_sheet.dart`, `features/rewards/presentation/pages/wallet_page.dart`.

### Home (`FlowHome`, `FlowHomeFull`)

- **Header row** (top padding = status bar + 12):
  - **Left:** area chip "Pasig ▾" → opens the area sheet (`FlowArea`).
  - **Right:** token pill (coin icon + balance "1,110", `goldSoft`/`socialText`) → Wallet; Search icon button → Search; Notifications icon button (with unread dot) → Notifications.
- **Category chips:** a horizontal row under the header: All · Social · Birthday · Wedding · Corporate · Other, single-select `FoxChip`. They filter the grid. Use the existing home categories (`features/home/domain/home_categories.dart`).
- **Video grid:** 2 columns of **9:16** tiles (179 wide in the mockup: 12 outer gutter, 8 gap), infinite scroll. Each `VideoTile` has:
  - **Duration** chip top-left ("0:24"), white on `glassOnMedia`.
  - **Bottom overlay** on a `mediaScrim` fade: title (Space Grotesk 700 14, white) and the category ("Social").
  - **Fit rule (TikTok style):** 9:16 media fills the tile (cover). Wider or squarer media (16:9, 4:5, 1:1) is **shown whole**: scaled to the tile width, centred vertically, with `mediaBg` above and below. Never crop a landscape video to fill.
  - **Tap:** an upright (9:16) video opens the upright player (`FlowVideo`); a wide video opens the wide player (`FlowVideoWide`).
- **Floating Map button:** a pill "Map" with a map icon, `ink` fill and white text, `floatShadow`, centred, sitting **16 above the bottom bar**. Opens the Map (`FlowMap`). It is not a tab.

### Search (`FlowSearch`)

- **Header:** back button + search field "What do you feel like?" (pill, 1.5 px `ink` border when focused).
- **Recent:** rows with an icon, the query, and a type chip (Event, Venues, Photos) on the right.
- **Recommended:** a new section under Recent, with rows like "Rooftop sunsets in Kapitolyo · Popular near you", "Live acoustic sets tonight · Tonight", "Free events in Pasig · Free entry". Each row has a reason line. Source: whatever the search API offers as suggestions; if there's nothing yet, put the list behind a provider that returns a static, localised list, and add a TODO naming the endpoint.
- **No category pills on Search** (removed in the redesign).

### Area picker (`FlowArea`, `FlowAreaPin`): Grab/foodpanda style

**Sheet** over Home, titled "Where are you?":

1. "Use my current location": a row with the found area as subtitle ("Kapitolyo, Pasig · found just now").
2. "Set it on the map", with the hint "Drag the map until the pin sits on your spot" → `FlowAreaPin`.
3. **Saved places:** Home, Work and "Add place", each with its address.
4. **Recent areas:** each with "Showing events here now" / "Last week".
5. Primary button **"Show events in Kapitolyo"**.

**Set on map** (`FlowAreaPin`): full-screen map with a fixed centre pin, and a hint chip "Move the map to set your spot". The bottom card shows the resolved area ("Kapitolyo, Pasig · Near Capitol Commons"), "Save as (optional)" chips Home / Work / Other, and **Confirm this spot**.

Use the existing `area_sheet.dart`, `device_locator.dart` and `area.dart`. Saved places may need a small store; reuse `lib/shared/places` (My places) if it fits.

### Map (`FlowMap`, `FlowMapPin`)

- **Top:** the same header and category chips as Home, then a count chip "10 events with videos near you".
- **Pins** are round video thumbnails (48) with a white ring and a small tail.
- **Tapping a pin** selects it (enlarged, `primary` ring) and shows an **event card** at the bottom: "3 of 10" pager, thumbnail with duration, category, title, "when · place · distance", price, spots left, friends going (avatar stack + label), and buttons **Details** (→ event detail, `FlowDetail`) and **I'm in** (→ Join, `FlowJoin`). Tapping the thumbnail plays the video.
- **Floating controls:** "List" pill (back to the grid) and a locate button.

### Notifications (`FlowNotifs`)

Back + "Notifications", filter chips All · Invitations · Bookings · Payments · Messages · Social, then rows (icon or avatar, sentence, time). Restyle the existing page; keep its data and grouping.

### Wallet (`FlowWallet`)

A balance card ("1,110 Tokens"), then "Recent" rows with a + / − amount (`successText` for earned, `ink` for spent). Restyle `wallet_page.dart`.

---

## Phase 3: Watch a video (canvas section 2)

Boards: `FlowVideo`, `FlowVideoWide`, `FlowVideoFull`, `FlowComments`, `FlowCommentMenu`, `FlowShare`, `FlowShareSend`, `FlowReposted`, `FlowPoster`.
Likely code: `features/republic/presentation/pages/videos_page.dart` and the reel/video widgets, `features/event` (event detail).

### Upright player (`FlowVideo`)

- **Full bleed**, swipe up/down between videos, muted autoplay and loop (keep the existing preload of next/previous).
- **Top row:** back, then the feed tabs **Friends · Following · For You** (For You is the default; active tab white and bold with an underline, others white at 70%).
- **Right rail,** bottom-anchored, each a 48 glass circle + count: **Like** (heart) 1.2K, **Comment** 86, **Save** (bookmark) 96, **Share** 214. Save sits **under** Comment.
- **Bottom left, the social block:**
  - poster row (avatar + name + handle, tappable → poster profile `FlowPoster`)
  - category eyebrow ("SOCIAL")
  - event title and "Tonight 6 PM · ₱350"
- **I'm in** button (`primaryStrong`) → Join.

### Wide video (`FlowVideoWide`, `FlowVideoFull`)

- **Upright phone:** the 16:9 video sits centred on black with the same rail and social block, plus a **Full screen** button under the video.
- **Phone turned sideways** (`FlowVideoFull`, 844 × 390):
  - **Top:** back, title, poster, ⋯ (vertical ellipsis), Share.
  - **Centre:** play/pause.
  - **Bottom:** time, scrubber and duration. Far left: Like / Comment / Save with counts. Far right: captions toggle and speed ("1x").
  - Controls auto-hide after 3 s; tap to show.

### Comments (`FlowComments`): TikTok model

Sheet, about 640 high, titled "86 comments".

- **Pinned comment** at the top with a "Pinned by creator" label. The creator's own comments carry a **Creator** badge; a comment the creator liked shows "Liked by creator".
- **Rows:** avatar, name, text, time, **Reply**, **Share**, and a like button with count on the right (heart toggles immediately, optimistic).
- **Replies** are indented one level under their parent; "View 3 more replies" expands.
- **Input bar** at the bottom: your avatar, "Add a comment…" field, @ button, send.

**Long-press a comment** (`FlowCommentMenu`): a sheet with the quoted comment, then:
- **Send in Messages** (a row of friends and groups),
- **Share outside FoxPassport** (Copy link, Text message, Email, More apps),
- Reply, Copy text, Report.

The creator also sees **Pin comment** (one pinned comment at a time).

Backend: replies, comment likes and pins need API support. Check `docs/BACKEND_INTEGRATION.md`. If an endpoint is missing, build the UI behind the repository interface, return `Left(Failure.notSupported)` (or the equivalent), hide the control, and list the gap in the PR.

### Share (`FlowShare`, `FlowShareSend`, `FlowReposted`)

Share sheet sections:

1. **Send in Messages:** search + a horizontal row of recent chats and groups, multi-select.
2. **On FoxPassport:** Repost (to your profile), Save to collection, Plan one like this.
3. **Share outside FoxPassport:** Copy link, Text message, Email, More apps (the system share sheet).
4. Footer: Not interested, Report.

- **Send** (`FlowShareSend`): with friends selected, a message field and a preview card show, and the button reads "Send to 2". Reuse the Republic "Send in message" logic.
- **Repost** (`FlowReposted`): a toast "Reposted to your profile · Your followers will see it in Following" with **Undo**; the Share icon shows a reposted state.

### Poster profile (`FlowPoster`)

Handle, avatar, counts (Events, Followers, Following), name with a HOST chip, "Pasig · Hosting since 2024", bio, **Follow** and **Message**, and tabs **Videos** and **Upcoming events**. This is the Event Foxer public profile (Phase 9). Build it once and reuse it.

---

## Phase 4: Join an event (canvas section 3)

Boards: `FlowDetail`, `FlowJoin`, `FlowTicket`.
Likely code: `features/event/presentation/pages/event_detail_page.dart`, `features/booking/presentation/pages/booking_flow_page.dart`, `features/tickets`.

### Event details (`FlowDetail`)

- **Top:** media header with "▶ Watch last week · 0:24".
- **Header:** eyebrow "SOCIAL · ROOFTOP · CHILL", the title, and a one-line pitch.
- **Fact grid** 2 × 2: When / Price / Where (distance) / Wear.
- **Friends going:** "3 you follow are going · 18 spots left".
- **Links:** "Plan one like this", then "More like this" as a horizontal row of cards.
- **Sticky bottom bar:** **I'm in · ₱350**.

### Confirm (`FlowJoin`)

A sheet over the detail page: summary (title, "Tonight 6 PM · 1.2 km"), ticket count stepper, total, and **Get my ticket · ₱350**. Payment stays on the existing Stripe flow. This sheet only replaces the confirm step's look.

### Ticket (`FlowTicket`)

"You're going", event card, QR code (white tile with `ink` code, for scanner contrast), "Show this at the door", **Invite friends**, **Back to home**.

---

## Phase 5: Republic tab (canvas section 4)

Boards: `FlowRepublic`, `FlowRepublicFeed` (a tall board showing every post type), `FlowRepublicReact`, `FlowRepublicWho`, `FlowRepublicMenu`, `FlowRepublicSearch`, `FlowRepublicCompose`.
Code: `lib/features/republic/` (`republic_page.dart`, `post_page.dart`, `compose_post_page.dart`, `saved_posts_page.dart`, the post card widgets).

### Structural changes

- **Remove the Reels view from the Republic tab.** No Posts | Reels switch, no reels shelf. Video is watched from Home.
  - **Video posts** in the feed still play inline (muted, looping). Tapping one opens the **Home video player** (Phase 3), not a Republic reels page.
  - Retire `videos_page.dart` as a Republic destination, or keep it only as that player.
- **Sort and section filters** become an always-visible chip row instead of two icon menus:
  - first chip is sort: ink fill, swap icon, "For you" ⇄ "Recent", tapping toggles;
  - a 1 px divider;
  - then All · Community · Marketplace · Partners (single-select, selected = `primarySoft` style).
- **Header:** "Republic" (screen title), Search icon button, and a red **+** (`filledPrimary`) that opens the composer.

### Feed (`FlowRepublic`, `FlowRepublicFeed`)

From top to bottom:

1. Composer row: avatar, "What's on your mind?", photo and poll icons.
2. Featured post.
3. Feed.

The floating "↑ 4 new posts" pill (`primaryStrong`, `pillShadow`) appears under the chips when the socket reports new posts. A **"From earlier"** divider (eyebrow between two hairlines) marks resurfaced posts in For you. Loading uses skeleton cards and "Loading more…".

**Post card** (`surface`, radius 20, 1 px `line`, 12 inner padding):

- **Featured banner** (only on a featured post): a `goldSoft` strip "★ Featured in Republic".
- **Author row:**
  - avatar 40 and name; if the author is a Foxer, a **RoleChip** that opens that role's profile (Phase 9);
  - "3h · edited";
  - ⋯ button.
- **Verification chips** under the author row: "Verified booking" (success pair), "Verified venue stamp" (gold pair), "Venue spotlight" (venue pair).
- **Text:** 14.5, "See more" fold. `#tags` and `@mentions` in `primaryText` 700; a tag opens search.
- **Media:** the first photo is full card width (4:5). Galleries as today.
- **Counts line:** overlapping top-3 reaction emojis + total on the left; "12 comments · 3 reposts · 4 shares" on the right (zero counts hidden). Tapping it opens "Who reacted".
- **Action bar:** Like · Comment · Share, equal thirds, 44 high, above a hairline.
  - Once you react, the Like slot shows the reaction's emoji and name in `primaryStrong`.
  - **Comment** opens the comments sheet from Phase 3.
  - **Share** opens the share sheet from Phase 3, with a "Say something about this…" line under Repost.

**Embeds** (all inside the card, radius 14–16):

| Embed | Look |
|---|---|
| Stamp | `goldSoft` panel, dashed gold border, fox stamp, "PASSPORT STAMP", place and date |
| Poll | Option buttons 44 high, 1.5 px border. After voting, each fills to its share (`primarySoft` for yours, `chip` for others) with %; "✓" on yours; "55 votes · you voted · ends in 2 days". Before voting: "Tap to vote". Keep "Your vote didn't go through." |
| Marketplace listing | 16:9 image, eyebrow (GEAR / VENUE / SERVICE / EVENT), title, meta, price, then **[Rent gear / Book venue / Book service / Get tickets]** + **Message** |
| Partner announcement | `InkCard`: gold eyebrow "OFFICIAL PARTNER FOXER OPPORTUNITY", text, gold pill **Contact partner** (ink text) |
| Venue spotlight | Venue listing card + **Book venue** + **Message** |
| Repost | "Paul reposted" line above the author; the quoted original as a `ground` card with thumbnail, author, text and "Original post · 4d" |
| Review | `ground` panel with a 4 px gold left border, stars, the quote, "Review of …" |

### Hold Like (`FlowRepublicReact`)

Long-press on Like:

- The screen dims (`scrimFocus`), and the **held Like button stays lit** above the scrim.
- A **ReactionPicker** (Republic set) appears just above it, left-aligned with it, caret pointing at the button.
- A small hint chip "Slide, then let go" sits beside the button.
- Slide to pick and release to react; releasing outside cancels.
- Haptic tick on each emoji change.

### Who reacted (`FlowRepublicWho`)

Sheet (about 560 high):

- **Tabs:** All 128 · ❤️ 64 · 😂 38 · 👍 26 · Reposts 3.
- A line "Also 1 sent in Messages · 4 shares".
- **Rows:** avatar with the reaction emoji at its corner, name, context ("Event Foxer · follows you", "2 mutual friends"), and **Follow** (primary) or **Following** (outline).

### Post menu ⋯ (`FlowRepublicMenu`)

Sheet:

- **Top:** three quick buttons: Save (bookmark in `primaryStrong`), Copy link, Share.
- **Others' posts:** Hide post, Report post (danger), Block {name} (danger).
- **Your own posts** show Edit post and Delete post (danger) instead.

Report keeps the existing reason picker.

### Search (`FlowRepublicSearch`)

- **Search field:** back button + "#rooftop" in the field + clear button.
- **Chips:** the same sort/section row as the feed, so search and filters combine.
- **Results:** "12 posts tagged #rooftop" with **Follow tag**, then compact result rows (thumbnail 72, author + role chip, two-line text, "3h · 128 reactions").
- **Related tags** as outline chips.
- **Empty state:** keep "No posts match "{query}"" + Clear search.

Follow tag is new. If the API doesn't support it, hide it and note the gap.

### New post (`FlowRepublicCompose`)

- **Top bar:** ✕, "New post", **Post** (disabled until valid; shows "Posting… N%" then "Posted").
- "Draft restored" banner (success pair) when a draft was restored.
- **Segmented control:** Story · Poll · Spotlight. Spotlight shows only for Venue Foxers and carries a small venue-colour star.
- **Author row:** avatar + name, and a visibility chip "🌐 Public ▾" (Public / Followers / Only me).
- **Text field:** "Share something with the Republic".
- **Poll builder:** numbered option fields, "+ Add option", "Fill at least 2 options to post."
- **Bottom tray:**
  - an attachment row for an uploading video (file name, size, % and progress bar, remove ✕);
  - **Photos 0 of 10** and **Video** buttons;
  - the note "Videos up to 100 MB. Video posts also show up in Home."

---

## Phase 6: Bookings tab (canvas section 5)

Boards: `FlowBookings`, `FlowBookingsHistory`, `FlowBookingDetail` (tall, 1700), `FlowBookingCancel`, `FlowDirections`, `FlowNavigating`, `FlowArrived`.
Code: `lib/features/tickets/presentation/pages/tickets_page.dart` (the tab), `features/spaces/presentation/pages/booked_event_page.dart`, `features/booking`.

### List (`FlowBookings`, `FlowBookingsHistory`)

- **Header:** "Bookings" and an **Upcoming | History** underline tab bar (the board takes `initialTab`).
- **Upcoming:**
  - **"Next up" hero card:** "Starts in 3 h 20 min", title, "Tonight, 6:00 PM · Capitol Commons rooftop", "Going · 2 guests". Buttons: **Show pass** (primary) and **Directions**. Then three summary rows that open the matching section of the booking (Directions "1.2 km · 8 min", Guests "2 of 2 coming", Perks "3 included"), and **Manage booking**.
  - **"Later":** compact rows with a date block (FRI / 12 / DEC), title, meta and a status chip ("Going", "Waiting for the venue").
- **History:** grouped by month. Each row: title, "Sat 29 Nov · 3 guests · Free", a status chip (Attended / Cancelled) and actions: Rate the night, View receipt, Book again.

### One booking (`FlowBookingDetail`)

- **Header:** back, "Your booking", eyebrow "SOCIAL · TONIGHT", title, "Tue 9 Dec · 6:00 to 10:00 PM", and Going / 2 guests chips.
- **Numbered sections:** each a `surface` card, radius 22, with a Space Mono "01" in `primaryStrong` and a title.

| # | Section | Contents |
|---|---|---|
| 01 | Your pass | Booking number "FOX-2412", QR, "Admits 2", "Show this at the door…", **Open pass** + **Add to wallet** |
| 02 | Getting there | "1.2 km · 8 min drive", a small map preview (tappable), address, "Doors open 5:30 PM", **Get directions** (one full-width primary button) |
| 03 | Your group | People rows with "Coming" chips; **Invite a friend** + **Group chat** |
| 04 | Perks included | "3 perks": each perk with its condition ("One per guest, at the bar before 7 PM") |
| 05 | Manage booking | Change guests, Contact the host ("usually replies in an hour"), **Cancel booking** (danger) with "Free until 3:00 PM today" |

> **There is no "Book a ride".** Getting there offers **in-app directions only**. Don't add ride-hailing links or buttons.

### Cancel (`FlowBookingCancel`)

Sheet titled "Cancel Golden Hour Rooftop?":

- **Fact rows:** Refund (700 Tokens, in full), Your guest (Bianca's pass stops working), Free until (3:00 PM today).
- The rule text.
- **Cancel booking** (danger) and **Keep my booking**.

### In-app directions (`FlowDirections`, `FlowNavigating`, `FlowArrived`)

These are new screens: a full-screen route pushed from Getting there, with no bottom bar.

**1. Route preview (`FlowDirections`)**

- **Map** with: your location (`location` dot, 4 px white ring, soft halo), the route line (`route`, 7 wide on an 11-wide white casing), and the destination pin (`primaryStrong`, label chip "Capitol Rooftop · L5" in `InkCard` style).
- **Top:** back button + a **From/To card** ("Your location" → "Capitol Rooftop, Level 5", dotted connector, swap button). Re-center button under it.
- **Bottom sheet:**
  - **mode tabs** Drive / Walk / Commute, each showing its time (selected = `primarySoft` style). Switching updates everything below.
  - big ETA "8 min · 1.2 km", route description ("via Meralco Ave · light traffic"), and an arrival chip "Arrive 5:12 PM · Doors 5:30 PM" (success pair).
  - an info panel with the **Entrance** and **Parking** tips from the booking or venue.
  - **Start** (primary, 54 high).

**2. Turn-by-turn (`FlowNavigating`)**

- Map zoomed and heading-up, with your position as a direction arrow in a halo.
- **Instruction card** (`InkCard`) at the top: turn icon in a 56 tile, distance "200 m" (28/700) and "Turn right onto Meralco Ave". Under it, a darker strip "Then ↰ turn left into Capitol Commons".
- **Chips and buttons:** traffic chip ("● Light traffic"), current street name chip, voice mute and re-center buttons above the bottom bar.
- **Bottom bar:** "5 min" (success text) · "0.8 km · arrive 5:12 PM", route-overview button, and **End** (danger).

**3. Arrived (`FlowArrived`)**

Sheet:
- "You're here" (flag in a success tile);
- "arrived 5:11 PM, doors open 5:30";
- last-bit-on-foot and parking tips;
- **Open pass** (primary) and **Message venue** (opens the venue inbox chat, Phase 7).

Implementation notes:

- Use the map stack the app already uses (`flutter_map` with `latlong2` is in `pubspec`; check what `features/home` uses for the globe/map). Style the tiles to the map tokens where the tile provider allows it.
- Routing needs a directions API. If the backend or app has none yet:
  - add a `DirectionsRepository` interface in `features/booking/domain` (or a new `features/directions`) with `route(from, to, mode)` returning distance, duration, polyline and steps;
  - add a fake implementation for the mock backend;
  - name the real provider as an open question (Google Directions, Mapbox, OSRM).
- Turn-by-turn needs location updates and step progression. If full voice guidance is too much for one PR, ship the route preview + Arrived first, and turn-by-turn without voice second; say so in the PR.
- "Commute" in the mockup shows a jeepney then a walk. That is sample text. Show whatever the provider's transit mode returns, and hide the Commute tab if the provider has no transit.
- Doors-open time and entrance/parking tips come from the booking/venue. Hide each line when it's missing.

---

## Phase 7: Messages tab (canvas section 6)

Boards: `FlowMessages`, `FlowChat`, `FlowChatActions`, `FlowChatCompose`, `FlowChatMenu`, `FlowChatRequest`, `FlowNewMessage`.
Code: `lib/features/messages/` (`messages_page.dart`, `messages_chat_page.dart`, realtime and repository).

### Inbox (`FlowMessages`)

- **Header:** "Messages", Search icon button (swaps the title for a search field, as today), red compose button → New message sheet.
- **Filter chips:** All · Bookings · Groups · **Requests (2)**. Single-select; selected = ink fill + white text; the count badge sits inside the Requests chip. Search combines with the chip.
- **On "All":**
  - a **"2 message requests"** row at the top (two overlapping avatars, "Nightshift PH and Leo Garcia", chevron); tapping it switches to the Requests chip;
  - then eyebrow **PINNED**, the pinned chats;
  - then eyebrow **ALL CHATS**.
- **On Requests:** request rows, then the note "They won't know you've seen their message until you accept."
- **Conversation row** (padding 10 × 16):
  - `FoxAvatar` 52: round for people and groups (group icon on a tinted circle), square radius 14 for venue/event owner inboxes; online dot.
  - **Line 1:** pin icon if pinned, name, verified tick, and an inbox tag chip ("Venue inbox", "Event inbox", or a role chip for Foxers).
  - **Line 2 (booking chats only):** ticket icon + context label ("Golden Hour Rooftop · 4 guests"), 11.5 `muted`.
  - **Line 3:** preview. "You: …" in `muted`; "typing…" in `primaryText` italic; "Wants to message you" in `primaryStrong` 700; unread previews in `ink` 600.
  - **Right side:** time (`primaryStrong` 700 when unread) and an unread count badge.
- **States:** keep loading, "No messages yet.", search-no-results and "Couldn't load messages" + Retry.

### Chat (`FlowChat`)

- **Top bar** (`surface`, hairline below): back, avatar 40, name + tick, subtitle ("Venue inbox · typing…" in `primaryText` when typing, else "Online" or role labels), ⋯.
- **Booking banner:** an `InkCard` pinned under the top bar, with "ABOUT THIS BOOKING", the title, "Sat 13 Dec · 5 PM · 4 guests" and a white **View ticket** pill.
- **Message list:** anchored to the bottom, newest at the bottom.
  - date pills ("Yesterday", "Today") in `chip`.
  - **theirs:** `surface` bubble with 1 px `line`, radius 18/18/18/6, left. **Mine:** `primaryStrong` bubble with white text, radius 18/18/6/18, right.
  - time under a bubble ("10:20 AM · edited"); **Seen** under your latest read message.
  - **quoted reply** strip inside the bubble: on theirs, a `ground` panel with a `primaryStrong` left bar; on mine, white at 16% with a white bar.
  - **reaction chips** overlapping the bubble's bottom edge.
  - **photos:** one large, several in a 2-column grid (square cells, 3 gap).
  - **shared Republic post:** a card with author, image strip and 2-line text, `primaryStrong` 1.5 px border when it's mine.
  - typing indicator bubble (three dots).
- **Composer:** photo button, rounded "Type a message" field (`ground` fill), round send button (`primaryStrong`).

### Hold a message (`FlowChatActions`)

The screen dims (`scrimFocus` + a light blur if cheap). The held bubble lifts (scale 1.03) and three things appear around it:
- a **ReactionPicker** (chat set) above it; your current reaction is pre-highlighted in `primarySoft`;
- a small menu below it: Reply, Edit, Delete (danger), each with a trailing icon;
- Edit and Delete only for your own messages (Edit only for text).

### Replying with photos (`FlowChatCompose`)

Above the field:
- a **reply strip** ("Replying to Capitol Rooftop" in `primaryStrong` + the quoted text + ✕);
- a **photo strip** of 72 thumbnails, each with file name and a ✕ badge, plus a dashed "+ 2 of 10" tile.

Editing uses the same strip with "Editing" instead.

### ⋯ menu (`FlowChatMenu`)

A popover anchored under ⋯ with two rows: Mute notifications ("Still shows in your inbox") and Pin chat / Unpin chat ("Pinned chats stay on top").

### Message request (`FlowChatRequest`)

- **Top of the chat:** an intro block with avatar 72, name + tick, role chip, "3.1K followers · Follows Aya Mendoza and Marco Dela Cruz", and **View profile**.
- **Then** their message.
- **Instead of the composer:** "{name} wants to message you. They won't know you've seen this until you accept." and two buttons: **Decline** (outline, danger text) and **Accept** (primary). Keep the toasts.

### New message (`FlowNewMessage`)

A tall sheet:
- "New message" + close;
- "Search Foxers" pill field;
- **Results** rows (avatar with online dot or square inbox avatar, name, tick, role or inbox chip, "@handle · you've chatted before" / "4 mutual friends", chevron);
- **Recent** rows.

Keep "No Foxers found." and the error states. There is still no "create a group" action (the app has none).

---

## Phase 8: Passport tab (canvas section 7)

Boards: `FlowPassport`, `FlowPassportOther`, `FlowPassportMenu`, `FlowRewards`, `FlowSaved`, `FlowNewCollection`.
Code: `lib/features/passport/presentation/pages/passport_page.dart`, `features/profile/presentation/pages/citizen_profile_page.dart` (`CitizenProfileView`), the Passport branch in `app_routes.dart`, `features/rewards`, `features/favorites`, `lib/shared/places`.

### Information architecture

The redesign splits the tab into three layers.

**1. Public profile (TikTok style):** what anyone sees.

**2. Private tools behind ☰:** Wallet, Rewards, My places, Match requests, Become a Foxer, Settings, Help.

**3. Rewards:** its own screen.

This replaces the long hero footer (Wallet row, the 2 × 2 rewards grid, Saved row, My places row) and the stats strip. Concretely:

- **Remove** the `heroFooter` column from the Passport route, and the stats strip.
- **Rename** the Activity tab → **Posts**.
- **Move** the Matches tab → ☰ "Match requests" (it also shows in Bookings). **Move** the Earn tab → ☰ "Become a Foxer".
- **Saved** becomes a **locked tab** on your own profile.

### Your Passport (`FlowPassport`)

- **Top bar:**
  - **left:** the **space switcher pill** ("● Citizen ▾", coloured dot per role) → Switch space sheet (Phase 9);
  - **centre:** "@handle";
  - **right:** ☰ → Passport menu.
- **Header:** centred, scrolls away.
  - avatar 88 with the accent ring;
  - name + verified tick;
  - **counts row** Following · Followers · Stamps (tappable → People / Stamps);
  - bio;
  - **meta line:** location chip · "Since 2025" · small round social-link buttons (IG, TT, www);
  - **buttons:** **Edit profile** · **Share profile** · a **token pill** "🪙 1,240" (gold pair) → Rewards.
- **Sticky `UnderlineTabBar`:** Stamps 14 · Posts 8 · Badges 6 · 🔒 Saved.

| Tab | Content |
|---|---|
| Stamps | 3-column `StampTile` grid (keep the sample DVO/BAG stamps behaviour for new users) |
| Posts | 3-column 9:16 grid of your Republic posts with view counts; tapping opens the post or player |
| Badges | 3-column badge tiles: icon circle, name, rarity chip, "Unlocked 9 Dec" or "3 more events" when locked |
| Saved (locked) | "🔒 Only you can see what you saved", then collection rows (thumbnail 56, name, "12 saved", chevron) → `FlowSaved` |

- If the person has Venue/Provider services, an **Offerings** tab appears before Saved, as today.
- Keep pull to refresh, loading, error + Retry and the 1.1× text cap.

### Someone else's Passport (`FlowPassportOther`)

- **Top bar:** back, "@handle", ⋯.
- **Header:** same as yours, with no accent ring, plus a Partner tag if relevant. Buttons: **Follow** (primary, wide) · **Message** · a suggested-people icon button.
- **Tabs:** Posts · Stamps · Badges · Offerings (Gear and Services cards with prices). No token pill and no Saved tab.

### ☰ menu (`FlowPassportMenu`)

A sheet over your Passport:

- **Identity row:** avatar 44, name, "@handle · Citizen", QR button (your profile QR).
- **YOURS ONLY:**
  - Wallet ("1,240 Tokens", gold icon)
  - Rewards ("2 more bookings to your next reward")
  - My places ("4 places you've added")
  - Match requests ("2 waiting · also in Bookings")
- **GROW:** Become a Foxer ("Host, list a venue, gear or talent"; ink icon circle) → the existing roles / apply flow.
- **ACCOUNT:** Settings and privacy, Help.

### Rewards (`FlowRewards`)

- **Header:** back + "Rewards".
- **Wallet balance:** `InkCard` with the coin, "1,240 Tokens" and **Open wallet** (white pill) → Wallet.
- **Next reward:** a `primarySoft` card: "NEXT REWARD", "2 more bookings to Milestone 4", what it gives, and a 5-segment progress bar.
- **2 × 2 tiles:** Leaderboard ("#18 in Pasig this month"), Milestones ("3 of 8 reached"), Challenges ("2 active"), Achievements ("6 earned · 12 locked"). Each opens the existing page.
- **"Active challenges":** cards with title, description, a "+80" token chip and a progress bar "1/2".

### Saved (`FlowSaved`, `FlowNewCollection`)

Restyle the existing saved collections and the new-collection flow. Entry is now the locked Saved tab.

---

## Phase 9: Passport by user type (canvas section 7b)

Boards: `FlowPassportSpaces`, `FlowVenueFoxer` (+ `Own`), `FlowProviderFoxer` (+ `Own`), `FlowEventFoxer` (+ `Own`), `FlowCoordinator` (+ `Own`).
Code: `features/foxer/presentation/pages/foxer_profile_page.dart`, `features/passport/presentation/pages/foxer_passport_page.dart`, `features/roles`, `features/spaces` (space switching), `features/profile`.

### Model

Every user is a Citizen. Approved roles (`RoleType`: `venueFoxer`, `providerFoxer`, `eventFoxer`) add a **space**. `organizer` (Event Coordinator) is an **assignment** to an event or venue, not a space. `investor` is not shown on mobile.

**One profile component, two viewers.** Build a single `PassportProfile` that takes the profile, the viewer (`self` / `visitor`) and the active space, and composes:

- **The shared TikTok header** (Phase 8), plus **role chips** under the name, one per role, from 0.3. A person with two roles shows both (the Event Foxer mockup shows Event + Venue).
- **A role-first tab list.** Citizen tabs (Posts, Stamps, Badges) follow the role tab.
- **Owner-only blocks** (`viewer == self`): an `InkCard` **Foxer score card**, "+ List …" dashed buttons, and status chips on listings.
- **Visitor-only blocks:** a role CTA strip under Follow / Message.

The same widget backs the poster profile from Phase 3.

### Per role

| Role | Header extras | Tabs | Visitor sees | Owner sees |
|---|---|---|---|---|
| **Citizen** | none | Stamps · Posts · Badges · 🔒 Saved | Phase 8 "someone else's" | Phase 8 "your own" |
| **Venue Foxer** | chip "Venue Foxer · Mayor of 2 venues"; counts Following · Followers · **Events held** | **Venues** · Posts · Reviews · Stamps | CTA strip "📍 Mayor of 2 venues in Pasig" → map. Venue cards: 96 thumbnail, name + "Mayor" gold chip, area, "Up to 120 guests · ★ 4.9 (86)", "From ₱18,000 / night", **See packages here** + **On map** | Score card ("YOUR VENUE FOXER PASSPORT", score 86, "Gold Mayor", Perks link, This month ₱84K / 6 Bookings / 4.9★, perk line); "+ List a venue"; each venue with a status chip (Live / Pending review "Admin is reviewing it") and Edit · Calendar · Packages |
| **Provider Foxer** | chip "Provider Foxer · DJ · Photography"; counts … · **In packages** | **Services** · **Gear** · Posts · Reviews | CTA strip "In 6 packages you can book". Note: "Jules is booked through packages." Service rows (name, description, price). Gear 2-column cards (image, name, "₱2,500 / night", availability "Free Sat 13 Dec" in success text) | Score card ("Silver Provider", ₱31K / 6 in packages / 4.8★); **request card** "2 Event Foxers want you in a package" + **Review**; "+ Add a service"; each line with status and "In 4 packages" |
| **Event Foxer** | chips Event Foxer (+ others held); counts … · **Guests** | **Packages** · Posts · Reviews · Stamps | Package cards: 16:9 image with "218 booked" overlay chip, title, lines ("Capitol Rooftop · DJ by @jules.sounds · Grazing table"), "From ₱1,450 / guest" + **Book** | Score card ("Platinum Event Foxer", Commission ₱48K / 32 bookings / 4.9★, "Commission on every line"); "+ Build a package"; each package with status, "You earned ₱12,400" or "Waiting on 1 line", and Edit lines · Bookings · Share |
| **Coordinator** | chips Citizen + "Coordinator · 1 event" | Stamps · Posts · Badges (a Citizen profile) | A small "HELPS RUN" card (event thumbnail, name, "Sat 13 Dec · for @aya.plans") above the tabs | "YOUR ASSIGNMENTS": one card per event (**Check in guests** primary + **Run sheet**) and per venue (**Venue chat** + **Calendar**); note "Access comes from each event or venue. It ends when the Foxer removes you." Token pill instead of a score card |

Reviews tab (Venue, Provider, Event): a rating summary card ("4.9 ★★★★★, 86 reviews from checked-in guests") and review cards (avatar, name, stars, text, "Event · date").

Citizens book **packages**, not providers directly. That is why provider pages point to packages rather than offering a Book button.

### Switch space (`FlowPassportSpaces`)

Opened from the space pill on your own Passport. It's a sheet titled "Switch space" with the line "Your profile, tabs and ☰ tools change with the space."

- **Rows** (36 icon circle in the role colours, title, subtitle, trailing state):
  - Citizen ("Book events, collect stamps", ✓ when current);
  - each approved role ("Mayor of 2 venues", "6 packages · ₱48K commission", chevron);
  - roles **pending approval** greyed with a "Pending" gold chip and "Waiting for admin approval".
- Eyebrow **NOT A SPACE:** "Coordinating · 1 event · shows on your Citizen profile" → the Coordinator own view.
- **Apply for another role** (ink, full width) → Become a Foxer.

Switching a space changes the Passport tab's content and the ☰ menu. Whether it also swaps the whole app shell to the existing role-space shells (`SpaceLayout`, venue/event/provider/organizer shells in `app_routes.dart`) is an **open question for Paul**. Until it's answered, keep today's behaviour for the shell and only change the Passport content.

---

## Testing and done-ness (every phase)

- `flutter analyze` clean, `flutter test` passing, `flutter run -d chrome --web-port=8085` smoke-checked.
- **Widget tests** for each new shared component and for key states of each redesigned screen: loading, empty, error, owner vs visitor, selected chip, poll before/after vote, request bar, and so on.
- **Golden tests** (if the repo uses them) for the bottom bar, a post card, a conversation row and the Passport header.
- **Integration tests** in `integration_test/`: update the ones that find widgets by label text in the bottom bar, since labels are now hidden. Find by semantics label instead.
- **Strings:** every new string goes into `lib/l10n` ARB files. No literals in widgets.
- **Accessibility:** semantics labels on icon-only buttons, 44+ tap targets, text scale up to the existing 1.1× cap without overflow.
- **PR description:** list what was built, which boards it matches, any backend gaps (as open questions with the endpoint you'd need), and screenshots.

## Open questions for Paul

1. **Space switching:** should choosing a Foxer space in "Switch space" also switch the app to that role's own shell and bottom bar, or only change the Passport tab?
2. **Directions provider:** which routing provider and plan (Google Directions, Mapbox, OSRM)? Is transit ("Commute") required at launch?
3. **API support:** endpoints for comment replies, comment likes and pins, Follow tag, and Search recommendations. Which exist today?
4. **Ratio chips on Home tiles:** the Home mockup prints the media ratio ("9:16", "16:9") on each tile. Was that a reviewer annotation (don't ship) or a real label?
5. **Dark mode:** the Night out dark tokens are defined. When should the dark theme and a toggle ship?
