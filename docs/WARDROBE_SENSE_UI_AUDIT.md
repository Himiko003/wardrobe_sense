# Wardrobe Sense — Anti-Slop UI/UX Audit & Redesign Roadmap

**Date:** 2026-12-06  
**Scope:** Read-only UI/UX & Design System Audit of `wardrobe_sense/mobile` (Flutter Web + Mobile)  
**Baseline Preserved:** Backend `161/161` Jest tests pass, Flutter `129/129` tests pass, Xendit Sandbox E1 UAT complete, `PAYMENT_PROVIDER=MOCK` default active. No source files, business logic, payment flows, or database schemas were modified.

---

## 0. Skills Loaded & Active Audit Framework

Only skills actually present and read on disk in this session were used:

| Skill | Source Path | Applied Audit Lens |
| :--- | :--- | :--- |
| `antislop` (core) | `C:\Users\USER\.agents\skills\antislop\SKILL.md` | Hard Gates (`R-02`, `R-03`, `R-17`, `R-18`, `R-23`–`R-28`, `R-32`–`R-40`), Purpose-Gate (`R-01`, `R-04`, `R-06`–`R-10`, `R-12`–`R-14`, `R-19`, `R-22`), Quality Locks (`R-05`, `R-11`, `R-15`, `R-16`, `R-20`, `R-21`, `R-29`–`R-31`), Craftsmanship (`C-1`–`C-5`) |
| `antislop-ui` | `C:\Users\USER\.agents\skills\antislop-ui\SKILL.md` | Glassmorphism/glow/shadow dose caps, card homogeneity, decorative dots/stripes/arrows, eyebrow pill clutter |
| `antislop-human` | `C:\Users\USER\.agents\skills\antislop-human\SKILL.md` + `contrast-check.py` | Computed WCAG AA color contrast ratios, focus rings, keyboard traps, color-only feedback, non-text contrast, target affordances |
| `antislop-layoutmobile` | `C:\Users\USER\.agents\skills\antislop-layoutmobile\SKILL.md` | Responsive breakpoints, 2-column grid rigidity, horizontal clipping, fixed bottom bar occlusion, `<44px` tap targets |
| `antislop-copywriting` | `C:\Users\USER\.agents\skills\antislop-copywriting\SKILL.md` | AI buzzwords, generic CTAs, fabricated fallback analytics, inconsistent voice |
| `frontend-ui-engineering` | `C:\Users\USER\.agents\skills\frontend-ui-engineering\SKILL.md` | Component sizing/colocation (>200-line red flag), widget duplication, state handling, semantic accessibility |

**Design Direction Check (R-37):** Preserves the user-directed **Light Sage Luxury Editorial** identity (`#FBF9F5` Warm Ivory canvas, `#F2EFE9` Warm Stone secondary surface, `#E6ECE8` Soft Mist Sage tint, `#8FA395` Light Sage accent, `#233329` Deep Olive CTA, `#1C1D1B` Botanical Charcoal ink, paired with `Cormorant Garamond` + `Plus Jakarta Sans` + `DM Mono`). Recommended **Liveliness Dials** for the upcoming redesign: **`ENERGY 2 / RHYTHM 2 / MOTION 1`** (composed editorial calm with selective asymmetric focal moments and subtle non-looping state transitions).

---

## 1. Existing Design System Assessment

### 1.1 Color Palette & Computed WCAG Contrast (`antislop-human/contrast-check.py`)

Inspected `lib/design/tokens/app_colors.dart` and `lib/app/theme/app_theme.dart`:

| Pairing (`Foreground` on `Background`) | Computed Ratio | WCAG AA Normal (`4.5:1`) | WCAG AA Large (`3.0:1`) | Where Observed in Code |
| :--- | :---: | :---: | :---: | :--- |
| `#1C1D1B` (`primaryTypographyInk`) on `#E6ECE8` (`sageSurfaceTint`) | **14.12:1** | PASS | PASS | Editorial headlines, match score labels |
| `#FBF9F5` (`primaryCanvas`) on `#233329` (`deepLuxuryAccent`) | **12.66:1** | PASS | PASS | `PrimaryButton`, `AppButtonVariant.filled`, `PAID` badge |
| `#B84234` (`danger`) on `#FBF9F5` (`primaryCanvas`) | **5.16:1** | PASS | PASS | Validation errors, destructive buttons |
| `#686E66` (`secondaryMutedText`) on `#FBF9F5` (`primaryCanvas`) | **4.98:1** | PASS | PASS | Body subtitles, helper labels |
| `#686E66` (`secondaryMutedText`) on `#F2EFE9` (`secondarySurface`) | **4.56:1** | PASS *(thin margin)* | PASS | Dossier card labels, card subtitles |
| **`#686E66` (`secondaryMutedText`) on `#E6ECE8` (`sageSurfaceTint`)** | **4.37:1** | **FAIL** | PASS | Muted helper text placed inside Mist Sage containers |
| **`#8FA395` (`primaryBrandAccent`) on `#FBF9F5` (`primaryCanvas`)** | **2.55:1** | **FAIL** | **FAIL** | `SectionLabel` index (`terracotta` -> `#8FA395`), `RefreshIndicator(color: AppColors.acid)`, `SavedOutfitsScreen` active bookmark, onboarding `'PHILOSOPHY // 01'` text (`AppColors.acid` on `#ECE7DE` is even lower) |
| **`#FBF9F5` (`primaryCanvas`) on `#8FA395` (`primaryBrandAccent`)** | **2.55:1** | **FAIL** | **FAIL** | `AppButtonVariant.accent` text on sage button background |
| **`#9EA69D` (`inkFaint`) on `#FBF9F5` (`primaryCanvas`)** | **2.38:1** | **FAIL** | **FAIL** | `curator_id_card.dart`, `language_selection_sheet.dart` muted metadata & trailing icons |

### 1.2 Token Drift, Legacy Remnants & Component Duplication

1. **Abandoned Dark/Aurora Design Layer Coexisting in `lib/design/`:**
   - `app_colors.dart` contains ~50 redundant/aliased tokens from an older dark cyber-editorial palette (`voidBlack`, `obsidianVoid`, `acidVolt`, `highMatchVolt`, `bone`, `boneDim`, `terracotta`), where `acid`, `acidVolt`, and `terracotta` now silently alias `#8FA395` (`primaryBrandAccent`), while `voidBlack` maps to `#161E18` and `bone` maps to `#1C1D1B`.
   - `design/widgets/editorial.dart` (`EditorialScaffold`, `EditorialHeader`) still hardcodes `AppColors.voidBlack` background + `AuroraBackground` + `AppColors.acid` text (`lightSage` on dark/light collision), creating a trap if any screen uses it.
   - `shared/components/app_destination_screen.dart` is an unused placeholder screen (`"FOUNDATION SCREEN"`, `borderRadius: 24`) that should be removed during cleanup.
2. **Continuous GPU Shader Loops (`GrainOverlay`, `AuroraBackground`, `ChromeOrb`):**
   - `GrainOverlay` runs a perpetual ~18fps `Ticker` across the entire viewport on `SplashScreen`, `LoginScreen`, `RegisterScreen`, `ForgotPasswordScreen`, `HomeScreen`, and `WardrobeScreen`.
   - `OnboardingScreen` runs `AuroraBackground` (continuous `Ticker` + `TiltSource`) plus `ChromeOrb`. Although gated by `AppMotion.ambient(context)`, continuous full-screen fragment shaders on Web CanvasKit add GPU churn without meaningful visual payoff on Warm Ivory.
3. **Inconsistent Radii & Surface Vocabulary (R-11):**
   - `AppTheme.cardTheme` defines `BorderRadius.circular(4)` with `#F2EFE9` + `#DCE2DD` border, while `ProfileScreen` uses `#FFFFFF` + `BorderRadius.circular(16)` + drop shadow; `OnboardingScreen` uses `8px` chips; `WardrobeScreen` search/category chips mix `999px` pills (`All`, `Tops`) with `4px` search boxes; `FloatingNavBar` uses `999px` pill outer & inner containers; `ProductCard` mixes `4px` image frames, `3px` match badges, and `circle` wishlist toggles.
4. **Duplicate Shared Widgets:**
   - **Three separate product card implementations:** `shared/widgets/product_card.dart` (`ProductCardView`), `features/shop/presentation/widgets/product_card.dart` (`ProductCard`), and inline `_CommerceProductCard` inside `shop_home_screen.dart`.
   - **Duplicate frosted glass wrappers:** `design/widgets/primitives.dart` (`GlassSurface`) and `shared/widgets/floating_glass_container.dart` (`FloatingGlassContainer`).
   - **Four inconsistent back-button styles:** circular bordered `IconButton` (some 36-40px inside `Padding(8)`), `GlassIconButton`, bare `IconButton`, and custom `_GlassBackButton` in `wardrobe_item_detail_screen.dart`.
5. **Monolithic Screen Files (>200-Line Red Flag):**
   - 22 of 25 screen files exceed 200 lines; four exceed 1,300 lines (`wardrobe_item_detail_screen.dart`: 1,999 lines; `home_screen.dart`: 1,880; `wardrobe_add_item_screen.dart`: 1,684; `checkout_screen.dart`: 1,421; `shop_home_screen.dart`: 1,347).

---

## 2. Screen-by-Screen UI/UX Audit Findings (Code + Rendered Web UI)

Live inspection performed on `http://127.0.0.1:54321/` at **`390x844` (Mobile)** and **`1280x800` (Desktop)** using demo account `tester@wardrobesense.com` (read-only navigation; zero DB mutations).

### 2.1 App Shell, Navigation & Modals (`app_shell.dart`, `floating_nav_bar.dart`, `app_router.dart`)

- **Floating Bottom Dock Occludes Modals & Scroll Content (Critical):** Because `AppShell` renders `FloatingNavBar` as `Scaffold.bottomNavigationBar` around `StatefulNavigationShell`, `showModalBottomSheet` inside any tab branch (e.g. Shop `Filter & Sort`) opens inside the nested branch navigator **behind** the dock. The un-dimmed dock covers `"Apply Filters"` cleanly in both `390x844` and `1280x800`. Bottom-most cards on `Home`, `Wardrobe`, `Shop`, `Stylist`, and `Profile` also clip behind the dock.
- **No Desktop/Tablet Navigation Adaptation (R-03):** At `1280x800`, `FloatingNavBar` stretches ~`1248px` wide across the bottom instead of transitioning into a left `NavigationRail` / top editorial bar or centered compact dock (`maxWidth: 460`).
- **Sluggish Pill Animation & Visual Misalignment (`floating_nav_bar.dart`):** Active indicator uses `AnimatedPositioned(duration: AppMotion.slow)` (`760ms`), causing the sage pill to visually trail behind the selected icon (`Wardrobe`, `Stylist`, `Profile`) during rapid navigation. Labels sit in `9.5px` DM Mono (`letterSpacing: 0.8`) with an extra `3px` active dot next to text and a decorative `5px` dot above `Stylist`'s sparkle icon.
- **Sub-Route URL Hash Drift:** Pushing sub-routes (`Register`, `Forgot Password`, `Product Detail`, `Shopping Bag`, `Orders`, `Order Detail`) in Flutter Web does not consistently update browser URL state (stays on `#/auth/login`, `#/shop`, `#/profile`), hurting web deep-linking and back semantics.
- **Web Runtime Console Errors:** Every page load logs `GET /drift_worker.js -> HTTP 404` (`Failed to fetch a worker script`) and `Uncaught` at `main.dart.js:7271`.

### 2.2 Auth & Onboarding (`splash`, `login`, `register`, `forgot_password`, `onboarding`)

- **Login (`login_screen.dart`), Register (`register_screen.dart`), Forgot Password (`forgot_password_screen.dart`):**
  - Strength: Only flow with an intentional desktop breakpoint (`isWide >= 900` split layout). Editorial arch photo + Cormorant Garamond italic `"identity"` works well on Warm Ivory.
  - Issues: `WARDROBE SENSE // ISSUE 01` + `ACCOUNT VERIFICATION` eyebrows (`R-06`/`R-09`); password visibility toggle `IconButton`s lack semantic labels (`R-39`); error fallback uses `Icons.auto_awesome` (`R-04`); keyboard `Tab` wrapped inside form fields without clearly focusing `Sign In` / `Create one` cleanly; `"Forgot password?"` button lacks `44x44` hit box height (`R-03`); `GrainOverlay` runs unnecessarily behind static forms.
- **Onboarding (`onboarding_screen.dart`, 1,279 lines):**
  - Combines `AuroraBackground` continuous shader + `ChromeOrb(size: 78)` + `GlassSurface` (`HarmonicPaletteBar`) + `AppColors.acid` (`#8FA395`) `'PHILOSOPHY // 01'` eyebrow pill on `#ECE7DE` (fails contrast) + `"intelligent neural graph"` buzzword copy + `'Interactive Three Pillars'` template section (`R-05`, `R-09`, `R-16`, `R-25`). Has 4 `LayoutBuilder`/size hints for some sub-widgets, yet outer `PageView` content still lacks a centered desktop `maxWidth` container.
- **Splash (`splash_screen.dart`):** Uses `GrainOverlay` and low-opacity `mutedTaupe` (`0.4` alpha) loading motif (`R-25`).

### 2.3 Home (`home_screen.dart`, 1,880 lines)

- **Mobile (`390x844`) Header Clipping & Collision (Critical):**
  - The top-right `"• 28°C • CASUAL CAMPUS"` pill **overflows and clips off the right edge** of `390px` (`"CASUAL C"` cut off).
  - `"TODAY'S LOOK // ISSUE SELECTION"` collides with `"CURATED ENSEMBLE"` (`"...SELECTIONCURATED..."` with `0px` gap).
- **Broken Collage Overlay Geometry (Critical):**
  - `"• 94% MATCH"` badge overlaps and hides `"01 // TOP"`.
  - `"02 // BOTTOM"` card overlaps the lower-left portion of `"01 // TOP"`; `"01 // TOP"` displays stark white studio padding inside `#F2EFE9`; seeded photo mapping mismatches (`02 // BOTTOM` renders a handbag, `04 // ACCESSORY` renders jeans above `03 // FOOTWEAR`).
- **Bottom Occlusion & Desktop Stretch:** `"Essential Black Pocket Tee & Olive Military Cargo Trousers"` collides behind `FloatingNavBar` on 390px initial view; at `1280x800`, collage, `"COMPLETE THIS LOOK"`, and twin copy-paste `"Wardrobe Concierge"` cards stretch edge-to-edge (`~610px` empty boxes).
- **Anti-Slop / Data Integrity & Dead Control:**
  - `_calculateUtilization` returns hardcoded `78` / `65` and `_calculateAverageCpw` returns `'Rp 48k'` when real usage data is absent (`R-17`, `R-38`).
  - Top-right Bell notification button only shows a SnackBar (`"Atelier notifications up to date."`, `R-26`).

### 2.4 Wardrobe (`wardrobe_screen.dart`, `wardrobe_item_detail_screen.dart`, `wardrobe_add_item_screen.dart`, `wardrobe_item_edit_screen.dart`)

- **Wardrobe Grid (`wardrobe_screen.dart`, 1,043 lines):**
  - Mobile (`390x844`): Category chips clip/scroll horizontally at right; titles truncate after 1 line (`Washed Indigo Denim Tr...`, `Classic Black MA-1 Bom...`); card metadata (`OUTERWEAR`, `WORN 0X`) is tiny (`9–10px`); top-right favorite toggle is `28x28` (`<44px` tap target, `R-03`).
  - Desktop (`1280x800`): Hardcoded `crossAxisCount: 2` expands cards to `~610px` wide so only 2 giant photos fill the viewport above the fold and their text labels fall offscreen.
- **Wardrobe Detail (`1,999` lines), Add (`1,684` lines), Edit (`564` lines):**
  - Over-engineered monoliths mixing form state, `GrainOverlay`, `Icons.auto_awesome_outlined`, custom `_GlassBackButton`, and unconstrained desktop widths.

### 2.5 Shop, Product Detail, Wishlist & JSON Catalog (`shop_home_screen.dart`, `product_detail_screen.dart`, `wishlist_screen.dart`, `json_catalog_screen.dart`)

- **Shop (`shop_home_screen.dart`, 1,347 lines):**
  - **Cluttered Chrome & Decorative Noise:** Masthead stacks `WARDROBE SENSE` + `[VOL. 04]` + **4 bordered square icon buttons** including the internal developer `/shop/json-catalog` grid icon exposed in customer UI (`R-24` / scope leak), followed by an infinite scrolling buzzword marquee (`"ARCHITECTURAL CUTS ✦ FRENCH FLAX LINEN ✦ SCULPTURAL KNITS ✦"` — `R-16`, `R-19`), search field, `"• AI WARDROBE GAP ANALYSIS [CURATED EDIT]"` card, diamond icon + `[8 CURATED]` pill, `[• 93% WARDROBE MATCH]` + circular `32x32` heart on every card (`R-03` `<44px` target), and a duplicate inline filter icon next to category chips lacking an accessible name (`R-39`).
  - **Keyboard Focus Trap (Critical, R-32):** On desktop (`1280x800`), repeated `Tab` presses loop exclusively between the search box and the `CURATED FOR YOUR WARDROBE` rail, blocking keyboard access to header buttons, category chips, catalog cards, and navigation.
  - **Desktop Layout:** `COLLECTION` grid stays hardcoded at `crossAxisCount: 2` even at `1280px`; search bar and gap banner span ~`1240px` full width.
- **Shop Filter & Sort Sheet (`catalog_filter_sheet.dart`):**
  - Shows **double drag handles** (`AppTheme.bottomSheetTheme.showDragHandle: true` + custom `Container` bar).
  - `"Apply Filters"` CTA is occluded by `FloatingNavBar` on both mobile and desktop (`useRootNavigator: true` missing).
- **Product Detail (`product_detail_screen.dart`, 990 lines):**
  - AppBar brand label `"AESTHETIC WORKS"` renders directly over dark denim hero photography without a gradient scrim (`R-25` contrast violation over photo).
  - Size chips display in database order (`32, 34, 30, 28`) rather than sorted ascending; tags print raw enum values (`ALL_SEASON`, `SMART_CASUAL`); low-stock banner uses `Icons.bolt_rounded` + `"curated atelier reserve"` copy with unescaped em dash (`—`, `R-02`); compatibility section repeats `[• 93% MATCH]` + `Icons.auto_awesome_rounded`.
- **Wishlist (`wishlist_screen.dart`, 152 lines):**
  - Hardcoded 2-column grid (no desktop columns), `RefreshIndicator(color: AppColors.acid, backgroundColor: AppColors.raised)` (legacy low-contrast `#8FA395` on `#ECE7DE`), generic `"Explore Collection"` CTA (`R-15`).
- **JSON Catalog (`json_catalog_screen.dart`, 710 lines):** Developer/legacy catalog screen still exposed from Shop's top bar.

### 2.6 Stylist, Stylist Chat & Saved Looks (`stylist_screen.dart`, `stylist_chat_screen.dart`, `saved_outfits_screen.dart`)

- **Stylist (`stylist_screen.dart`, 1,004 lines):**
  - Triple sparkle (`Icons.auto_awesome`) redundancy visible on screen simultaneously (`AppShell` tab, AppBar action, Consultation banner).
  - Consultation banner contains an `8px` uppercase `[ACTIVE]` micro-badge alongside `9.5px` uppercase text; `"STYLE TARGET"` chip row has no visible selected state when `selectedStyle == null` (looks indistinguishable from disabled or inactive controls); both chip rows clip right without scroll hints on `390px`; Look item cards are missing semantic grouping (`Semantics` absent on custom cards); 3rd item card clips behind the dock on `390px`; desktop `1280px` stretches thin full-width horizontal cards across ~`1240px`.
- **Stylist Chat (`stylist_chat_screen.dart`, 468 lines) & Saved Outfits (`saved_outfits_screen.dart`, 240 lines):**
  - `stylist_chat_screen.dart` uses another `9.5px` eyebrow (`AI PERSONAL STYLIST`) with sparkle glyph and bare `IconButton(Icons.arrow_back)` inconsistent with circular back buttons elsewhere.
  - `saved_outfits_screen.dart` uses `GlassIconButton(size: 40)` (`<44px`), `AppColors.terracotta` (`#8FA395`, low contrast!) for active bookmark icon, and unconstrained full-width cards on desktop.

### 2.7 Cart, Checkout, Orders & Payments (`cart`, `checkout`, `orders`, `order_detail`, `payment_status`, `profile`)

- **Cart (`cart_screen.dart`, 596 lines) & Checkout (`checkout_screen.dart`, 1,421 lines):**
  - Functional business flow is solid, but desktop (`1280px`) lacks centered `maxWidth` layout / two-column summary split; empty Cart displays `"Your Bag is Empty"` floating alone with `Explore Catalog ↗` (`R-15`, `R-08`).
- **Orders (`orders_screen.dart`, 316 lines), Order Detail (`order_detail_screen.dart`, 471 lines), Payment Status (`payment_status_screen.dart`, 416 lines):**
  - Phase D luxury dossier styling (`DossierCard`, `PaymentStatusBadge`, `PaymentChannelSelector`, `PaymentActionPanel`) is notably cleaner and more restrained than `Home`/`Shop`/`Onboarding`.
  - Minor polish items: redundant duplicate `[PAID]` badges in `Fulfillment Lifecycle` and `Payment Dossier` stacked `100px` apart; `Payment Reference` (`WS-PAY-...`) wraps awkwardly onto 2 lines; `PURCHASED ARCHIVES` thumbnail falls back to a blank gray square when item snapshot image is null; `OrdersScreen` empty CTA `"EXPLORE SHOP"` (`R-15`); sub-headers use `9.0–10.5px` uppercase DM Mono; whole `OrderDetailScreen` body coalesces into overly coarse semantics nodes; desktop stretches single-column cards full width.
- **Profile (`profile_screen.dart`, 445 lines) & Edit Profile (`edit_profile_screen.dart`, 230 lines):**
  - `ProfileScreen` mixes `#FFFFFF` `16px`-radius shadowed cards with the rest of the app's `#F2EFE9` `4px`-radius flat editorial cards (`R-11`/`R-12`).
  - Developer controls (`Environment`, `API Base URL` with `8.5px` `'CHANGE'` badge) sit exposed in primary profile scrolling order and collide behind the bottom dock (`Sign Out` pushed below fold).
  - `"Language / Bahasa"` chip renders a colored globe emoji alongside a monochrome globe leading icon (`antislop-ui`: Emoji as Decoration, `R-04`).

---

## 3. Anti-Slop Design Violations Matrix

| Rule | Severity | Specific Evidence in Wardrobe Sense |
| :--- | :---: | :--- |
| **R-02** *(Em dash in UI copy)* | LOW | `product_detail_screen.dart:437` (`"Only X left in stock — curated atelier reserve"`). |
| **R-03** *(Mobile responsiveness & tap targets)* | **HIGH** | `Home` `"28°C • CASUAL CAMPUS"` clips off 390px right edge; `Home` collage cards overlap (`02 // BOTTOM` over `01 // TOP`); bottom dock occludes `Filter & Sort` `"Apply Filters"` & bottom list items; `Wardrobe`/`Shop` cards fixed at `crossAxisCount: 2` on 1280px desktop; `ProductCard` (`32x32`), `WardrobeItemCard` (`28x28`), `SavedOutfits` (`40x40`), back wrappers (`<44px`) violate 44px tap targets. |
| **R-04** *(Generic AI icons & emoji)* | MEDIUM | `Icons.auto_awesome` on `Stylist` tab, AppBar, consultation card, `StylistChat`, `Login`/`Register` fallback; emoji in `Profile` `"🌐 EN"` chip; `Orders` `PaymentStatusBadge` semantic duplicate (`PAID PAID`). |
| **R-05 / R-14** *(Template layouts & copy-paste cards)* | MEDIUM | `Onboarding` `'Interactive Three Pillars'`; `Home` twin copy-paste `"Wardrobe Concierge"` cards; uniform unconstrained card stacks at 1280px. |
| **R-06 / R-09** *(Typography scale, eyebrow & capsule badges)* | MEDIUM | `8px–10.5px` uppercase tracked labels on nearly every screen (`WARDROBE SENSE // ISSUE 01`, `THE DAILY EDIT`, `THE ARCHIVE // COLLECTION`, `WARDROBE INTELLIGENCE`, `PHILOSOPHY // 01` eyebrow pill, `[ACTIVE]`, `[VOL. 04]`, `[8 CURATED]`, `[• 93% WARDROBE MATCH]`, `[CHANGE]`). |
| **R-08 / R-15** *(Button arrows & generic CTAs)* | MEDIUM | `AppButton` defaults `showArrow: true` placing `↗` circles or `→` on buttons everywhere; generic CTAs (`Explore Catalog`, `Explore Collection`, `EXPLORE SHOP`). |
| **R-10 / R-11 / R-12** *(Glass, radius & shadow consistency)* | MEDIUM | `BackdropFilter` across `FloatingNavBar`, `Shop` masthead, `Home` masthead, `GlassSurface`, `FloatingGlassContainer`; inconsistent radii (`2, 3, 4, 6, 8, 12, 16, 20, 24, 999`); `Profile` white drop-shadowed cards vs flat `#F2EFE9` `4px` system. |
| **R-16 / R-17 / R-38** *(AI buzzwords & unverified fallback metrics)* | **HIGH** | `Home` fallback fake analytics (`78%`, `65%`, `'Rp 48k'`); `"intelligent neural graph"`, `"seamless"`, `"curated atelier"`, marquee buzzwords (`"INTENTIONAL SILHOUETTES ✦ TACTILE LUXURY"`). |
| **R-19 / R-40** *(Continuous ticker motion & web assets)* | MEDIUM | `GrainOverlay` (~18fps loop on 6 screens), `AuroraBackground` (`Onboarding`), Shop infinite text marquee, sluggish `760ms` nav pill animation, `drift_worker.js` 404 console errors on Flutter Web. |
| **R-24 / R-26** *(Dead navigation & exposed dev routes)* | MEDIUM | `Home` notification bell only fires `"Atelier notifications up to date."` SnackBar; `Shop` exposes developer `/shop/json-catalog` grid icon; `Profile` exposes `API Base URL` dev sheet inline. |
| **R-25** *(Color contrast — WCAG AA)* | **HIGH** | Computed failures: `#8FA395` on `#FBF9F5` (`2.55:1`), `#FBF9F5` on `#8FA395` (`2.55:1` on `AppButtonVariant.accent`), `#9EA69D` on `#FBF9F5` (`2.38:1`), `#686E66` on `#E6ECE8` (`4.37:1`), `ProductDetail` dark title over dark denim photo without scrim. |
| **R-32 / R-39** *(Keyboard accessibility & semantics)* | **HIGH** | Desktop `Shop` `Tab` focus trap (loops search <-> carousel); missing semantic labels on password toggles, inline Shop filter icon, Stylist outfit cards; non-scrollable/un-signaled chip groups. |

---

## 4. Before Screenshots (Archived Visual Evidence)

All screenshots below were captured from the live rendered Flutter Web app (`http://127.0.0.1:54321/`) on 2026-12-06 and archived in [docs/screenshots/pre_redesign](screenshots/pre_redesign/):

- **Auth (`390x844`):** [Login](screenshots/pre_redesign/step_12_shot_1_login_mobile.png) · [Register](screenshots/pre_redesign/step_16_shot_1_register_mobile.png) · [Forgot Password](screenshots/pre_redesign/step_14_shot_1_forgot_password_mobile.png)
- **Home:** [Mobile Top (390x844)](screenshots/pre_redesign/step_20_shot_1_home_mobile.png) · [Mobile Scrolled](screenshots/pre_redesign/step_20_shot_2_home_mobile_scrolled.png) · [Desktop Top (1280x800)](screenshots/pre_redesign/step_50_shot_1_home_desktop_top.png) · [Desktop Scrolled](screenshots/pre_redesign/step_48_shot_1_home_desktop.png)
- **Wardrobe:** [Mobile (390x844)](screenshots/pre_redesign/step_20_shot_3_wardrobe_mobile.png) · [Desktop (1280x800)](screenshots/pre_redesign/step_52_shot_1_wardrobe_desktop.png)
- **Shop & Bag:** [Shop Mobile](screenshots/pre_redesign/step_23_shot_1_shop_mobile.png) · [Shop Filter Occlusion Mobile](screenshots/pre_redesign/step_25_shot_1_shop_filter_mobile.png) · [Product Detail Mobile](screenshots/pre_redesign/step_29_shot_1_product_detail_mobile.png) · [Shop Desktop](screenshots/pre_redesign/step_54_shot_1_shop_desktop.png) · [Shop Filter Desktop](screenshots/pre_redesign/step_58_shot_1_shop_filter_desktop.png) · [Empty Bag Desktop](screenshots/pre_redesign/step_60_shot_1_cart_desktop.png)
- **Stylist & Profile & Orders:** [Stylist Mobile](screenshots/pre_redesign/step_33_shot_1_stylist_mobile.png) · [Stylist Desktop](screenshots/pre_redesign/step_56_shot_1_stylist_desktop.png) · [Profile Mobile](screenshots/pre_redesign/step_40_shot_1_profile_mobile_390.png) · [Profile Desktop](screenshots/pre_redesign/step_46_shot_1_profile_desktop.png) · [Orders Mobile](screenshots/pre_redesign/step_40_shot_2_orders_mobile.png) · [Order Detail Mobile](screenshots/pre_redesign/step_42_shot_1_order_detail_mobile.png)

---

## 5. Recommended Visual Improvements & Prioritized Roadmap

### 5.1 Improvement Priorities

- **P0 — Critical Functional, Contrast & Layout Defects:** Fix modal occlusion by `FloatingNavBar`, `Home` 390px header overflow + collage overlap, fake fallback metrics (`78%`/`Rp 48k`), WCAG AA color contrast failures (`#8FA395`/`#9EA69D` text, `ProductDetail` hero scrim, `#686E66` on `#E6ECE8`), `<44px` tap targets, and Shop desktop keyboard focus trap.
- **P1 — Responsive Shell & Breakpoint Architecture:** Adaptive shell (compact centered dock `<=480px` on phone/tablet OR `NavigationRail` on `>=900px` desktop), `maxWidth` editorial content container (`1080–1200px` for grids, `720–840px` for forms/dossiers), adaptive 2/3/4-column grids (`Wardrobe`, `Shop`, `Wishlist`), and fast crisp `180–220ms` tab transitions.
- **P2 — Anti-Slop Visual Restraint, Copy & Token Cleanup:** Consolidate `app_colors.dart` tokens & delete legacy dark/aurora unused widgets (`EditorialScaffold`, `AuroraBackground`, `ChromeOrb`, continuous `GrainOverlay`), standardize radii (`4px` structural, `8px` sheets/dialogs, `999px` only for circular avatars/pill nav), remove `showArrow: true` button default, replace `auto_awesome` sparkle clutter & `// ISSUE 01`-style eyebrows + decorative status dots, sort product sizes ascending, remove emoji from language chip, hide developer tools (`JSON Catalog`, `API Base URL`) behind `kDebugMode` / subtle developer panel.
- **P3 — Code Modularity & Web Polish:** Split >1,000-line screen monoliths (`home_screen.dart`, `wardrobe_item_detail_screen.dart`, `shop_home_screen.dart`, `checkout_screen.dart`) into clean focused sub-widgets, merge the 3 duplicate product cards into 1 canonical `ProductCard`, unify back navigation buttons, and resolve web `drift_worker.js` console 404 warnings.

### 5.2 Proposed Redesign Phases (Awaiting Approval Before Implementation)

| Phase | Focus Area | Primary Targets | Verification & Acceptance Gate |
| :--- | :--- | :--- | :--- |
| **Phase R1** *(Foundation, Shell & Contrast)* | Clean `app_colors.dart` AA-compliant palette, remove legacy dark/aurora shader loops, fix `AppButton` arrow default & `CatalogFilterSheet` double drag handle + `useRootNavigator: true`, responsive `AppShell` (`NavigationRail` on desktop, compact dock on mobile, `200ms` pill sync), `<44px` hit-area fixes | `lib/design/**`, `lib/app/theme/app_theme.dart`, `lib/app/router/app_shell.dart`, `lib/shared/widgets/**` | `contrast-check.py` passes `>=4.5:1` on all text tokens; `Filter & Sort` CTA clickable & unoccluded at `390x844` and `1280x800`; `flutter test` + `flutter analyze` green. |
| **Phase R2** *(Core Editorial Screens: Home, Wardrobe, Shop)* | Redesign `HomeScreen` (real-only wardrobe stats/empty guidance, non-overlapping structured lookbook spread, remove dead notification bell or wire real notice, extract sub-widgets), responsive multi-column grids (`2 -> 3 -> 4` cols) in `Wardrobe` & `Shop`, fix `Shop` marquee removal + single canonical `ProductCard` + keyboard `FocusTraversalGroup` + sorted `ProductDetail` sizes + hero scrim | `features/home/**`, `features/wardrobe/**`, `features/shop/**` | Zero 390px horizontal clipping; `Tab` traverses entire `Shop` page; `Wardrobe`/`Shop` display 4 columns at `1280px`; before/after screenshot comparison. |
| **Phase R3** *(Stylist, Onboarding, Profile & Dossier Polish)* | Remove sparkle/buzzword clutter from `Stylist`, `StylistChat`, `Onboarding`, and `Auth`; clarify active `STYLE TARGET` selection (`All Styles` vs explicit selection); harmonize `Profile` to `#F2EFE9`/`4px` editorial surfaces, move dev settings under debug/advanced toggle, replace emoji flag; responsive `maxWidth` desktop layout on `Cart`, `Checkout`, `Orders`, `OrderDetail` (`PaymentStatusBadge` deduplication) | `features/onboarding/**`, `features/auth/**`, `features/stylist/**`, `features/profile/**`, `features/cart/**`, `features/checkout/**`, `features/payments/**` | Clean keyboard navigation, readable `>=11–12px` labels, zero regressions on Checkout/Order/Payment widget tests. |

---

## 6. Functional Regression Risks & Mitigation Plan

| High-Risk Flow | Specific Regression Risk During UI Refactor | Mitigation Guardrail |
| :--- | :--- | :--- |
| **Xendit Checkout & Order Payment Sync** (`Phase C/D/E1`) | Moving `OrderDetailScreen`, `PaymentStatusScreen`, `CheckoutScreen`, or changing `PaymentActionPanel` / `PaymentChannelSelector` bindings could break `WidgetsBindingObserver.onAppResumed()`, `orderPaymentControllerProvider`, channel enum serialization (`VA`, `QRIS`, `EWALLET`, `CARD`, `ALL`), or double-tap guards. | **Keep controllers, providers, models, and repositories untouched.** Only adjust visual layout containers (`ConstrainedBox`, typography, spacing, badge deduplication), keeping all button callbacks (`initiatePayment`, `syncNow`, `cancelOrder`) and keys intact. |
| **GoRouter Auth & Onboarding Redirects** (`app_router.dart`) | Changing `AppShell` (`StatefulNavigationShell` branches) or route definitions for desktop `NavigationRail` can break `goBranch`, deep links, or `/onboarding` return from `Profile`. | Keep all existing `GoRoute` paths and `StatefulShellBranch` indices identical; only swap the chrome inside `AppShell.build` based on `MediaQuery.sizeOf(context).width` and show modals with `useRootNavigator: true`. |
| **Drift Local Cache & Offline Sync** (`wardrobe_providers.dart`) | Refactoring `wardrobe_screen.dart` or `wardrobe_item_detail_screen.dart` widgets might accidentally drop pagination triggers (`_scrollController`), debounced search, or `userId` extra resolution. | Preserve state/controller bindings inside screen `ConsumerStatefulWidget` shells while extracting pure presentational widgets; verify Drift web asset handling separately without touching DB table schemas. |
| **Existing Automated Test Selectors** (`129/129` Flutter tests) | Renaming visible CTA labels (`"Explore Catalog"`) or altering `AppButton` arrow widgets or `Onboarding` step text can break existing `find.text(...)` widget test assertions. | Review `mobile/test/**` assertions alongside each approved phase and update matching widget tests only for intentionally revised copy while asserting identical behavioral callbacks. |
