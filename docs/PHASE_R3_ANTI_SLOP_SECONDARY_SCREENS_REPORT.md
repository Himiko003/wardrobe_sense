# PHASE R3 — ANTI-SLOP SECONDARY SCREENS & COMMERCE UI REPORT

**Project:** Wardrobe Sense  
**Phase:** R3 (Final Anti-Slop UI/UX Polish — Secondary Screens & Commerce Flow)  
**Date:** 2026-12-07  
**Environment Baseline:** `PAYMENT_PROVIDER=MOCK` (Local Backend `:3000`, Flutter Web `:54321`, Cloudflare Tunnel & Reverse Proxy stopped)  

---

## 1. Executive Summary

Phase R3 completes the **Anti-Slop UI/UX Refinement** across all secondary, authentication, AI stylist, profile, cart, checkout, and order/payment screens while preserving the Light Sage Luxury Editorial design system established in Phase R1 and core editorial screens from Phase R2.

All presentation edits were strictly isolated to the UI/widget and widget-test layers (`mobile/lib/**` presentation & localization widgets, `mobile/test/**`). No backend code, database schema, Xendit integration, Gemini AI prompt contracts, or pricing/inventory calculations were modified.

### Design & Engineering Skills Applied
- `antislop` (visual audit & anti-slop cleanup)
- `antislop-ui` (surface harmony, radius discipline, removal of superfluous chrome/badges)
- `antislop-human` (accessible `44px+` / `48px` hit targets, `Tooltip`/`Semantics`, `Material` ripple ancestry, WCAG AA contrast)
- `antislop-layoutmobile` (zero overflow down to `320x640` @ `1.25x` text scaling + proportional desktop splits up to `1920x1080`)
- `antislop-copywriting` (editorial clarity without synthetic issue labels or inflated AI jargon)
- `frontend-ui-engineering` (responsive `LayoutBuilder` breakpoints, clean `ConstrainedBox` widths, maintainable state wiring)

---

## 2. UI/UX Refactoring Summary (R3.1 – R3.6)

### R3.1 — Onboarding, Login, Register & Forgot Password
- **Files Modified:**
  - `mobile/lib/features/auth/presentation/screens/login_screen.dart`
  - `mobile/lib/features/auth/presentation/screens/register_screen.dart`
  - `mobile/lib/features/auth/presentation/screens/forgot_password_screen.dart`
  - `mobile/lib/features/onboarding/presentation/screens/onboarding_screen.dart`
  - `mobile/lib/features/onboarding/presentation/widgets/onboarding_stepper_bar.dart`
  - `mobile/lib/features/onboarding/presentation/widgets/curator_id_card.dart`
  - `mobile/lib/features/onboarding/presentation/widgets/style_archetype_card.dart`
  - `mobile/lib/features/onboarding/presentation/widgets/occasion_context_card.dart`
  - `mobile/lib/shared/widgets/inputs/app_text_field.dart`
- **Changes Made:**
  - Removed `'WARDROBE SENSE // ISSUE 01'`, `'ACCOUNT VERIFICATION'`, `'ATELIER REGISTRATION'`, `'NEW CURATOR PASS'`, and `'CREDENTIAL DISPATCH'` labels, replacing headers with calm `'WARDROBE SENSE'` editorial typography.
  - Replaced `Icons.auto_awesome` image fallbacks with domain-accurate `Icons.checkroom_outlined` and removed arch frame drop shadows.
  - Replaced mobile fixed `heroHeight` + `GrainOverlay` wrapper on Auth screens with intrinsic responsive hero heights + `MediaQuery.viewInsetsOf(context).bottom` padding so virtual keyboards and `1.25x` text scaling never cause bottom overflows.
  - Added `onFieldSubmitted` support in `AppTextField` for Enter-key submission across Login, Register, Forgot Password, and Edit Profile.
  - Replaced onboarding's `AuroraBackground`, continuous shader `ChromeOrb`, 3D `ExplodedStack` layer stack, `'PHILOSOPHY // 01'`, `'AESTHETIC CODEX'`, `'CHROMATIC MATRIX'`, `'LIFE VECTORS'`, `'IDENTITY ARCHIVE'`, `'PREFERENCE BLUEPRINT'`, `'AI PROTOCOL: ACTIVE'`, `'INTERACTIVE ATELIER PASS'`, and legacy `acidVolt`/`aiSlate` tokens with calm Light Sage surfaces (`AppColors.sageSurfaceTint`, `AppColors.secondarySurface`, `AppRadius.xs`) and centered `maxWidth: 720` desktop framing.
  - *Honest note on localized strings:* Because existing English localization keys in `app_en.arb` (`atelierEdition`, `manifestoDescription`, `pillarWardrobeTitle`) were kept intact for `l10n` continuity and `onboarding_screen_test.dart`, strings supplied by `AppLocalizations` (`WS // ATELIER`, `01. DIGITAL WARDROBE`, etc.) still render when `AppLocalizations` is active; only hardcoded slop labels and non-l10n widgets were changed.

### R3.2 — AI Stylist, Stylist Chat & Saved Looks
- **Files Modified:**
  - `mobile/lib/features/stylist/presentation/screens/stylist_screen.dart`
  - `mobile/lib/features/stylist/presentation/screens/stylist_chat_screen.dart`
  - `mobile/lib/features/stylist/presentation/screens/saved_outfits_screen.dart`
- **Changes Made:**
  - Removed decorative `Icons.auto_awesome` icons across AppBar, chat banner, Fit Critique button/sheet, chat avatars, and typing indicator (using clean `Icons.chat_bubble_outline_rounded`, `Icons.fact_check_outlined`, and `'WS'` editorial monogram tile).
  - Removed the synthetic green `'ACTIVE'` badge inside the Styling Consultation card and `'AI SYNTHESIS'` tag on the compatibility breakdown.
  - Clarified `STYLE TARGET` by adding an explicit **`All Styles`** chip (`selected: state.selectedStyle == null`) plus right-aligned active style indicator so default filtering is unambiguous.
  - Upgraded Stylist on desktop (`>= 960px`) to a centered `maxWidth: 1160` 2-column layout (context filters & consultation link on the left, outfit ensemble & rationale prominently on the right) and slimmed mobile ordering so outfits appear higher above the fold.
  - Fixed `320px` + `1.25x` horizontal `Row` overflows in `STYLE TARGET` header, Look match/pagination bar, and Breakdown header using `Expanded`/`Wrap`.
  - Centered `StylistChatScreen` (`maxWidth: 820`) and `SavedOutfitsScreen` (`maxWidth: 960`, 2-column grid at `>= 760px`), upgraded bookmark/delete controls to `44x44` accessible `IconButton`s with tooltips, and added `'Open AI Stylist'` action on empty saved looks.

### R3.3 — Profile, Edit Profile & Language Controls
- **Files Modified:**
  - `mobile/lib/features/profile/presentation/screens/profile_screen.dart`
  - `mobile/lib/features/profile/presentation/screens/edit_profile_screen.dart`
  - `mobile/lib/core/localization/widgets/language_selector_button.dart`
  - `mobile/lib/core/localization/widgets/language_selection_sheet.dart`
- **Changes Made:**
  - Harmonized white shadowed `borderRadius: 16` Profile and Edit Profile cards into flat `#F2EFE9` (`AppColors.secondarySurface`) + `AppRadius.xs` (`4px`) editorial groups wrapped in `Material` for proper `ListTile` hover/ink feedback.
  - Removed the blue `'🌐'` globe emoji in `LanguageSelectionSheet` and raw flag emojis in `LanguageSelectorButton`, replacing them with clean monochrome `Icons.language_outlined` + Light Sage styling.
  - Consolidated Orders (`My Orders & Payments`) and Wardrobe (`Digital Wardrobe`) cleanly above a structural divider separating **`SYSTEM & ENVIRONMENT • DEVELOPER`** (Environment, API Base URL chooser, and `JSON Catalog Archive (Dev)`).
  - Fixed `320px @ 1.25x` overflow on the `API Base URL` + `CHANGE` pill row via `Wrap` and added centered desktop `maxWidth: 840` (`ProfileScreen`) and `maxWidth: 640` (`EditProfileScreen`).

### R3.4 — Shopping Bag (`CartScreen`)
- **File Modified:** `mobile/lib/features/cart/presentation/screens/cart_screen.dart`
- **Changes Made:**
  - Removed `'INVOICE PREVIEW // ISSUE 01'` and `'PIECES'` micro-chrome; replaced with `'ORDER SUMMARY'` and natural `'1 item'` / `'N items'` copy.
  - Upgraded remove button and `+` / `-` stepper controls to minimum `36x36` hit targets with accessibility tooltips (`Remove <item>`, `Decrease quantity`, `Increase quantity`).
  - Added desktop 2-column split (`>= 900px`, `maxWidth: 1120`) with item list on left and sticky summary panel on right.
  - Replaced rigid price+stepper `Row` with `Wrap` + `FittedBox` subtotal scaling so `320px @ 1.25x` renders cleanly with zero horizontal overflow.

### R3.5 — Checkout (`CheckoutScreen` & Channel Selector)
- **Files Modified:**
  - `mobile/lib/features/checkout/presentation/screens/checkout_screen.dart`
  - `mobile/lib/features/payments/presentation/widgets/payment_channel_selector.dart`
- **Changes Made:**
  - Removed boxed step-number badges (`01`..`07`), trailing decorative step icons, `'INVOICE BREAKDOWN // ISSUE 01'`, and `'INSTANT'` / `'ACTIVE'` / `'STANDARD'` micro-badges.
  - Fixed courier option ETD wrapping (`SICEPAT - Besok Sampai Tujuan` + `1 Day`) by placing ETD inline cleanly (`'${option.etd} • ${option.description}'`).
  - Sharpened selected `PaymentChannelSelector` state with `1.5px` Deep Olive border, checkmark icon, `Flexible` text overflow safety (`320px @ 1.25x` clean), and taller accessible touch targets.
  - Added desktop 2-column split (`>= 960px`, `maxWidth: 1120`) keeping Checkout items/address/courier/payment/notes on left and docked Order Summary + Voucher + `PLACE ORDER` CTA on right.

### R3.6 — Orders, Order Detail & Payment Status
- **Files Modified:**
  - `mobile/lib/features/checkout/presentation/screens/orders_screen.dart`
  - `mobile/lib/features/checkout/presentation/screens/order_detail_screen.dart`
  - `mobile/lib/features/payments/presentation/screens/payment_status_screen.dart`
  - `mobile/lib/features/payments/presentation/widgets/payment_dossier_cards.dart`
  - `mobile/lib/features/payments/presentation/widgets/payment_action_panel.dart`
- **Changes Made:**
  - **Eliminated Duplicate `PAID` Badge:** `OrderDetailScreen` previously stacked `[✓ PAID]` in `FULFILLMENT LIFECYCLE` immediately above an identical `[✓ PAID]` in `PAYMENT DOSSIER`. Added `showStatusBadge` on `PaymentSessionSummaryCard` so Order Detail suppresses the redundant badge whenever order status and payment status agree (while preserving the badge if reconciliation or status divergence occurs).
  - Updated labels `'ORDER ARCHIVE'` -> `'MY ORDERS'`, `'PURCHASED ARCHIVES (N)'` -> `'ORDER ITEMS (N)'`, `'DESTINATION DISPATCH'` -> `'SHIPPING ADDRESS'`, `'PAYMENT DOSSIER'` -> `'PAYMENT SUMMARY'`.
  - Simplified `'MOCK SANDBOX SESSION'` dialog copy in `PaymentActionPanel` to neutral `'Sandbox Payment Session'` without internal Phase E implementation details while keeping sandbox `OPEN SESSION URL` and `CHECK STATUS` flows intact.
  - Applied responsive centering on `OrdersScreen` (`maxWidth: 920`) and `PaymentStatusScreen` (`maxWidth: 760`), plus a 2-column desktop split (`>= 960px`, `maxWidth: 1120`) on `OrderDetailScreen`.

---

## 3. Read-Only Technical Investigations (Deferred Backlog — Not Edited)

As requested, both technical runtime findings observed during live QA were investigated read-only without modifying backend or client networking/database code:

### Finding A: Clear Bag `DELETE /api/v1/cart` Returning HTTP 400 Bad Request
- **Observed Symptom:** Tapping `Clear Bag` in the UI receives `HTTP 400 Bad Request`, yet the UI Cart badge drops to `0`.
- **Root Cause Verified:**
  1. `ApiClient` (`mobile/lib/core/network/api_client.dart:17`) globally sets `'Content-Type': 'application/json'` on `Dio.BaseOptions.headers` for all requests.
  2. `DioCartRemoteDataSource.clearCart()` (`cart_remote_data_source.dart:70`) invokes `_dio.delete('/cart')` with `data == null` (empty body).
  3. The NestJS backend uses `FastifyAdapter` (`backend/src/main.ts:23`), whose JSON content-type parser rejects any empty-body request carrying `Content-Type: application/json` (`FST_ERR_CTP_EMPTY_JSON_BODY`) with `400 Bad Request` **before** authentication guards execute.
  4. Direct HTTP reproduction verified:
     - `DELETE http://127.0.0.1:3000/api/v1/cart` with `Content-Type: application/json` -> `HTTP 400`.
     - `DELETE http://127.0.0.1:3000/api/v1/cart` without `Content-Type` -> `HTTP 401` (reaches `AccessTokenGuard`).
  5. Why badge dropped to `0`: `CartNotifier.clearCart()` (`cart_providers.dart:71-77`) wraps the call in `AsyncValue.guard`, placing `cartNotifierProvider` into `AsyncError`, so `cartItemCountProvider` (`cartAsync.maybeWhen(data: ..., orElse: () => 0)`) falls back to `0` locally while database cart rows remain untouched.
- **Recommended Future Fix:** Add a Dio request interceptor stripping `Content-Type` when `options.data == null` (and fix `CartNotifier.clearCart()` error handling so server failures don't mask state as empty).

### Finding B: Missing `drift_worker.js` and `sqlite3.wasm` on Flutter Web
- **Observed Symptom:** Console logs `GET /drift_worker.js -> HTTP 404` and `GET /sqlite3.wasm -> net::ERR_ABORTED`, plus `"Failed to fetch a worker script."` on Web startup.
- **Root Cause Verified:**
  1. `AppDatabase._openConnection()` (`mobile/lib/core/storage/app_database.dart:29-32`) configures `DriftWebOptions(sqlite3Wasm: Uri.parse('sqlite3.wasm'), driftWorker: Uri.parse('drift_worker.js'))`.
  2. `mobile/web/` currently contains only `favicon.png`, `index.html`, and `manifest.json`; the two Drift Web Wasm/Worker assets are absent from `mobile/web/`.
  3. **Runtime Impact:** Local IndexedDB/SQLite web worker caching via Drift fails cleanly into non-cached fallback; remote API flows, auth (`flutter_secure_storage`), shop, stylist, cart, checkout, and orders continue functioning normally without UI crashes, though offline web persistence is disabled until the two assets are added to `mobile/web/`.

---

## 4. Verification & Multi-Viewport QA Results

### Static Analysis, Unit/Widget Tests & Build
| Check | Scope | Result |
|---|---|---|
| `flutter analyze --no-pub` | Full `mobile/` package | **0 issues found** (ran in 1.9s) |
| `flutter test --no-pub` | All suites (`143` baseline + `7` new R3 tests in `test/design/phase_r3_secondary_commerce_test.dart`) | **150/150 passed**, 0 failures, 0 skipped |
| `flutter build web --dart-define=API_BASE_URL=http://127.0.0.1:3000/api/v1` | Production Flutter Web bundle (`mobile/build/web`) | **Built cleanly** (49.2s) |

### Live Multi-Viewport Browser QA (`http://127.0.0.1:54321`, `PAYMENT_PROVIDER=MOCK`)
Tested in headless Chromium across all 7 required viewports plus `1.25x` text scaling in widget QA:
- `320x640` (Compact Phone — Auth, Register, Forgot Password, Stylist, Checkout, Order Detail): **0 overflow errors**, graceful text ellipsis on tight headers (`Order Detail`).
- `390x844` (Standard Phone — All R3 screens: Login, Register, Forgot, Onboarding, Stylist, Stylist Chat, Saved Looks, Profile, Edit Profile, Shopping Bag, Checkout, Orders, Order Detail): **All verified cleanly** (`28` After screenshots archived).
- `412x892` (Large Android Phone — Checkout): **Pass**, no clipping.
- `768x1024` (Tablet Portrait — Stylist, Checkout): **Pass**. *(Minor note: when resizing directly from mobile to 768px mid-session, the active bottom navigation pill highlight briefly lagged one frame behind the active route during layout transition.)*
- `960x800` (Small Laptop — Stylist): **Pass**, smooth transition to 2-column layout.
- `1280x800` (Desktop — Login, Stylist, Profile, Shopping Bag, Checkout, Order Detail): **Pass**, balanced 2-column commerce/stylist splits and centered profile container.
- `1920x1080` (Wide Desktop — Checkout): **Pass**, `maxWidth: 1120` preserves clean measure without stretching.

### Honest Scope & Unexecuted Live Cases
- Live Checkout **did not submit `PLACE ORDER`** to avoid mutating local backend/database order rows or generating extra dummy sessions during UI audit; `PaymentStatusScreen` states (`READY FOR PAYMENT`, `AWAITING PAYMENT`, `PAYMENT CONFIRMED`, `PAYMENT UNSUCCESSFUL`, `PAYMENT EXPIRED`, `ORDER CANCELLED`, `RECONCILIATION REQUIRED`) and `OrderDetailScreen` transition tests were instead verified through `payment_status_screen_test.dart`, `payment_visual_qa_test.dart`, `orders_and_detail_screen_test.dart`, and `phase_r3_secondary_commerce_test.dart`, plus live `OrderDetailScreen` inspection on settled historical order `WS-20261206-AX94`.
- Pre-existing `test/features/payments/presentation/screens/payment_visual_qa_test.dart` initially caught a `25px` overflow on `ALL PAYMENT METHODS` chip in `PaymentChannelSelector` at `320x640 @ 1.25x`, and new `phase_r3_secondary_commerce_test.dart` caught 5 additional `320x640 @ 1.25x` overflows and a missing `Material` ripple ancestor on `ProfileScreen` — all resolved cleanly before final `150/150` pass.

---

## 5. Archived Screenshot Evidence

- **Before Screenshots (`15` files):** `wardrobe_sense/docs/screenshots/phase_r3/before/`
  - Mobile (`390x844`): `before_login_390.png`, `before_stylist_390.png`, `before_stylist_chat_390.png`, `before_saved_outfits_390.png`, `before_profile_390.png`, `before_cart_390.png`, `before_checkout_390.png`, `before_orders_390.png`, `before_order_detail_390.png`
  - Desktop (`1280x800`): `before_login_1280.png`, `before_stylist_1280.png`, `before_profile_1280.png`, `before_cart_1280.png`, `before_checkout_1280.png`, `before_order_detail_1280.png`
- **After Screenshots (`28` files):** `wardrobe_sense/docs/screenshots/phase_r3/after/`
  - Auth & Onboarding: `after_login_390.png`, `after_login_1280.png`, `after_register_320.png`, `after_register_390.png`, `after_forgot_390.png`, `after_onboarding_390.png`
  - AI Stylist: `after_stylist_320.png`, `after_stylist_390.png`, `after_stylist_768.png`, `after_stylist_960.png`, `after_stylist_1280.png`, `after_stylist_chat_390.png`, `after_saved_outfits_390.png`
  - Profile: `after_profile_390.png`, `after_profile_1280.png`, `after_edit_profile_390.png`
  - Commerce & Orders: `after_cart_390.png`, `after_cart_1280.png`, `after_checkout_320.png`, `after_checkout_390.png`, `after_checkout_412.png`, `after_checkout_768.png`, `after_checkout_1280.png`, `after_checkout_1920.png`, `after_orders_390.png`, `after_order_detail_320.png`, `after_order_detail_390.png`, `after_order_detail_1280.png`

---

## 6. Next Recommended Actions (Post-R3 / Handover Preparation)

1. Proceed when ready with PC-to-Laptop handover checklist / Git staging review outside this phase.
2. Address deferred non-UI backlog items when touching networking/storage:
   - Strip `Content-Type` on body-less `DELETE`/`GET` Dio requests (fixes `DELETE /api/v1/cart` HTTP 400).
   - Add `sqlite3.wasm` and `drift_worker.js` to `mobile/web/` (eliminates Web worker console 404/aborted messages).
3. Proceed to **Phase E2** (public webhook tunnel / Android payment E2E) when ready on the target machine.
