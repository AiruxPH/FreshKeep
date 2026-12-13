# Offline change log

## 2026-12-13 (20:30 +08:00)

- **Reason for change:** User reported from mobile testing that (1) mobile browser top/bottom bars clipped the bottom controls, (2) the top hero subtitle was redundant, (3) step pill #3 stayed highlighted when Card 4 was centered, and (4) the 1-second intro felt cut short when a desktop tab pre-opened in the background.
- **Mobile viewport lock, header cleanup, step-sync & intro fix (`docs/index.html`, `docs/evaluate.html`, `docs/styles.css`, `docs/app.js`):**
  - **Mobile bar & safe-area adaptation:** Added `viewport-fit=cover`, `env(safe-area-inset-top)` / `env(safe-area-inset-bottom)`, `.page-shell--locked` (`height: var(--app-vh, 100dvh); overflow: hidden;`), and real-time `window.visualViewport.height` syncing in `docs/app.js` so the 3D card deck flex-fills the middle and `Previous`/`Next` controls stay visible above active mobile browser bars.
  - **Cleaner header:** Removed the redundant top hero subtitle on `docs/index.html`.
  - **Step-pill sync fix:** Replaced the `IntersectionObserver` threshold with exact center-distance detection inside `update3DCarousel()` so the active step pill always matches the centered card.
  - **Visibility-aware versioned intro:** Used versioned `sessionStorage` (`freshkeep_intro_seen_v1.1.0-20261213`) and deferred the `1000 ms` timer until `document.visibilityState === 'visible'` so pre-opened background tabs still show the full 1-second opening animation on first view and reset on site updates or browser restart.
- **Verification:** `node --check docs/app.js` exited with code `0`.

## 2026-12-13 (20:15 +08:00)

- **Reason for change:** User requested upgrading `docs/` into the official FreshKeep product website with a 1-second opening intro animation while keeping student research evaluation accessible.
- **Official website & research evaluation split (`docs/index.html`, `docs/evaluate.html`, `docs/styles.css`, `docs/app.js`):**
  - **1-second branded opening intro (`#intro-splash`):** Added a full-screen botanical green splash screen with the FreshKeep icon, title, and tagline that smoothly animates in and fades out after `1000 ms` (respecting `prefers-reduced-motion` and `sessionStorage` so returning from `evaluate.html` does not replay it).
  - **Official homepage (`docs/index.html`):** Added SEO meta tags, Open Graph & Twitter Card metadata, `SoftwareApplication` JSON-LD schema, and reorganized the 4-step 3D Coverflow deck into:
    1. **Features:** Interactive Mini Phone Preview (`Inventory`, `Drafts`, `Dashboard`, `OCR Crop`) + 6-feature highlight grid.
    2. **Download:** Segmented `Android APK` / `iPhone / Web App` switcher (`v1.1.0` direct APKs, Google Drive backup mirror, Firebase Web App) + collapsible release notes.
    3. **Setup:** 4-step Android install guide + 3-step Quick Start.
    4. **FAQ & Trust:** Interactive FAQ accordion, Privacy Policy summary, GitHub Issues support link, and Research Evaluation link.
  - **Dedicated evaluation page (`docs/evaluate.html`):** Separated the 6-item `localStorage`-backed evaluation checklist, Google Form survey CTA, and voluntary consented photo notice into `docs/evaluate.html`, linked cleanly from the header and footer.
- **Verification:** `node --check docs/app.js` exited with code `0`.

## 2026-12-13 (20:05 +08:00)

- **Reason for change:** User reported that the vertical scrollbar overlapped card edges/content on desktop and mobile, and requested a 3D Coverflow effect on the horizontal carousel.
- **Inset scrollbar & 3D Coverflow carousel (`docs/index.html`, `docs/styles.css`, `docs/app.js`):**
  - **Cause of scrollbar overlap:** `.deck-card` previously had `overflow-y: auto` directly on the rounded card container, placing the browser scrollbar over the curved border and padding.
  - **Scrollbar fix:** Moved vertical scrolling into an inner `.card-scroll` container (`overflow-y: auto; scrollbar-gutter: stable; overscroll-behavior-y: contain;`) inside an outer clipped `.deck-card` (`overflow: hidden; padding: 0;`), with a styled thin inset scrollbar (`6px` width, `margin-block: 10px`).
  - **3D Coverflow effect:** Added `requestAnimationFrame`-driven `update3DCarousel()` in `docs/app.js` applying `perspective(1100px)`, `rotateY(±14deg)`, `scale(0.90–1.0)`, `translateZ(-40px–0px)`, and `.is-center` elevation shadow across both mobile and desktop (respecting `prefers-reduced-motion`).
- **Verification:** `node --check docs/app.js` exited with code `0`.

## 2026-12-13 (19:28 +08:00)

- **Reason for change:** User requested redesigning `docs/index.html` to eliminate long vertical scrolling by turning sections into a horizontal swipeable card deck that meets modern UI/UX standards.
- **GitHub Pages horizontal card-deck redesign (`docs/index.html`, `docs/styles.css`, `docs/app.js`):**
  - **4-step horizontal scroll-snap deck:** Organized the page into a compact above-the-fold hero, a 4-step pill navigation bar (`1. Get App`, `2. Install`, `3. Tasks`, `4. Survey`) with animated progress bar, a centered CSS `scroll-snap-type: x mandatory` card deck with subtle side-card peek, and `Previous` / `Next` + `ArrowLeft`/`ArrowRight` keyboard navigation.
  - **Card 1 platform switcher:** Added an accessible segmented switcher (`Android APK` vs `iPhone / Web App`, auto-selecting `iPhone / Web App` on iOS user agents) keeping `v1.1.0` direct APK links, Google Drive backup mirror, and `https://freshkeep-app-94c9e.web.app` cleanly organized.
  - **UI/UX & accessibility polish:** Added a Light/Dark theme toggle (`localStorage` + `prefers-color-scheme`), `localStorage`-backed evaluation task checklist with progress bar and `Reset` button (updated to reflect multi-categories, drafts, and OCR manual cropping), collapsible `Offline & Privacy Notice`, `>= 44px` tap targets, `:focus-visible` rings, and `prefers-reduced-motion` support.
- **Verification:** `node --check docs/app.js` exited with code `0`.

## 2026-12-07 (20:58 +08:00)

- **Reason for change:** User requested rebuilding Web & Android release APKs and redeploying Firebase Hosting after the OCR `RawImage` crop fix and multi-draft schema `v12` update.
- **Web build & Firebase Hosting (`build/web` → `https://freshkeep-app-94c9e.web.app`):**
  - Rebuilt release web bundle (`flutter build web --release --no-pub`, `127.1s`, Wasm dry run succeeded) and deployed 42 files to `freshkeep-app-94c9e`.
  - Verified live HTTP `200 OK` on `/` (`text/html; charset=utf-8`) and `/sqlite3.wasm` (`application/wasm`).
- **Android split-ABI release APKs (`build/app/outputs/flutter-apk/`):**
  - Rebuilt split-ABI release APKs (`flutter build apk --release --split-per-abi`, `235.3s`):
    - `app-armeabi-v7a-release.apk` (`27.9 MB`)
    - `app-arm64-v8a-release.apk` (`34.4 MB`)
    - `app-x86_64-release.apk` (`36.3 MB`)

## 2026-12-07 (20:50 +08:00)

- **Reason for change:** User reported from testing that (1) moving the crop box on `CropScanImageScreen` caused the preview image to turn black, and (2) `Add groceries` needed support for saving and resuming multiple independent drafts.
- **1. OCR crop black-image root cause & fix (`lib/ocr/crop_scan_image_screen.dart`):**
  - **Cause of bug:** `FoodPhoto.bytes` returns a defensive `Uint8List.fromList(_bytes)` copy on every access, so passing `widget.photo.bytes` to `Image.memory(...)` inside `build()` allocated a new byte array on every `setState()` during crop dragging, causing `MemoryImage` cache misses and blank/black frames while re-decoding.
  - **Fix:** Switched the crop preview to `RawImage(image: _decoded, ...)` using the already-decoded `dart:ui.Image` synchronously with zero re-decoding, and expanded corner handle hit targets to `40×40` px for smoother mobile dragging.
- **2. Multiple saved grocery drafts — SQLite schema `v11 → v12` (`lib/domain/draft/grocery_draft_models.dart`, `lib/data/migrate_v12_multiple_drafts.dart`, `lib/data/draft/grocery_draft_storage.dart`, `lib/data/inventory_database.dart`):**
  - Removed the `CHECK(id = 1)` single-row restriction on `grocery_drafts` (adding `title TEXT` and `AUTOINCREMENT`), upgraded `grocery_draft_photos` to `(draft_id, row_index)` with `ON DELETE CASCADE`, and migrated any existing `v11` draft losslessly.
  - Added `countSavedGroceryDrafts()`, `listSavedGroceryDrafts()`, `loadGroceryDraftById()`, per-draft `deleteGroceryDraft()`, and in-place `saveGroceryDraft()` updates returning the active `draftId`.
- **3. Multi-draft UI (`lib/widgets/draft/saved_drafts_sheet.dart`, `lib/widgets/draft/draft_exit_dialog.dart`, `lib/add_groceries_dialog.dart`, `lib/inventory_screen.dart`):**
  - Added `SavedDraftsSheet` listing saved drafts newest-first (auto-titled from the first food name or optional custom title in `showDraftExitDialog`) with 1-tap resume, per-draft delete, and **Start new entry**.
  - Added a **`Drafts (N)`** button on `InventoryScreen` when drafts exist; tapping `Add groceries` with saved drafts opens the drafts sheet, and saving/discarding an `AddGroceriesScreen` session deletes only its own `_activeDraftId`.
- **Verification (`test/ocr_experiment_test.dart`, `test/grocery_draft_test.dart`):**
  - `flutter analyze` passed (`No issues found!`).
  - `flutter test -j 1` passed (**153/153 tests passing**, including `RawImage` drag stability and multi-draft persistence/UI tests).

## 2026-12-07 (15:36 +08:00)

- **Reason for change:** User published GitHub Release `v1.1.0` (`https://github.com/AiruxPH/FreshKeep/releases/tag/v1.1.0`) and updated the Google Drive backup mirror files in-place.
- **Landing page (`docs/index.html`):**
  - Updated version badge from `v1.0.0` to `v1.1.0`.
  - Updated direct Android APK download URLs to `v1.1.0` (`app-arm64-v8a-release.apk` at `34.3 MB` and `app-x86_64-release.apk` at `36.3 MB`), keeping the existing Google Drive backup mirror link intact.

## 2026-12-07 (15:30 +08:00)

- **Reason for change:** User requested deploying the updated schema v11 release web bundle to Firebase Hosting (`freshkeep-app-94c9e`).
- **Web deployment (`build/web` → `https://freshkeep-app-94c9e.web.app`):**
  - Deployed 42 files via `npx -y firebase-tools@latest deploy --only hosting --project freshkeep-app-94c9e --non-interactive`.
  - Verified live HTTP `200 OK` on `/` (`text/html; charset=utf-8`) and `/sqlite3.wasm` (`application/wasm`).

## 2026-12-07 (15:24 +08:00)

- **Reason for change:** User requested building the release Web bundle and Android release APKs after the schema v11 post-presentation revisions.
- **Web release bundle (`build/web`):**
  - Built release web bundle (`flutter build web --release --no-pub`, `113.1s`, Wasm dry run succeeded); verified `build/web/index.html` and `build/web/sqlite3.wasm`.
- **Android split-ABI release APKs (`build/app/outputs/flutter-apk/`):**
  - Built split-ABI release APKs (`flutter build apk --release --split-per-abi`, `222.0s`):
    - `app-armeabi-v7a-release.apk` (`27.9 MB`)
    - `app-arm64-v8a-release.apk` (`34.3 MB`)
    - `app-x86_64-release.apk` (`36.3 MB`)

## 2026-12-07 (15:15 +08:00)

- **Reason for change:** Implemented all 7 post-presentation revisions plus category/storage tooltips requested after teacher review.
- **1. Global tap-outside keyboard dismissal (`lib/widgets/dismiss_keyboard_on_tap.dart`, `lib/main.dart`, `lib/add_groceries_dialog.dart`, `lib/edit_batch_dialog.dart`, `lib/inventory_screen.dart`, `lib/stock_action_dialog.dart`):**
  - Wrapped `MaterialApp.builder` in `DismissKeyboardOnTap` (`GestureDetector` with `HitTestBehavior.translucent`) so tapping outside any text field unfocuses the active keyboard without blocking buttons or scroll gestures, and added `ScrollViewKeyboardDismissBehavior.onDrag` on scrollable forms/lists.
- **2. Multi-category entries, mold/aging keywords, tooltips & non-food context awareness (`lib/domain/food_category.dart`, `lib/domain/category_and_storage_descriptions.dart`, `lib/domain/suggest_food_categories.dart`, `lib/domain/suggest_food_category.dart`, `lib/domain/item_context_advisory.dart`, `lib/domain/batch.dart`, `lib/domain/inventory_query.dart`, `lib/widgets/category_chips_selector.dart`, `lib/widgets/storage_tooltip_helper.dart`, `lib/widgets/item_context_banner.dart`, `lib/widgets/category_recommendation_banner.dart`, `lib/stock_action_dialog.dart`, `lib/inventory_screen.dart`, `lib/batch_details_screen.dart`, `lib/edit_batch_dialog.dart`):**
  - Upgraded `BatchDraft` and `BatchDetailsDraft` from single `category` to `List<String> categories` (`FoodCategory.normalizeList` auto-clears `'Other'` when a specific category is picked) with `"matches any"` Inventory filtering and JSON-array SQLite encoding (`FoodCategory.encodeStorage`/`decodeStorage`).
  - Added `'Non-Food & Household'` (medicine, vitamins, toiletries, cosmetics, cleaning supplies, pet food, batteries) to `FoodCategory.all` (10 categories), expanded `'Leftovers & Prepared'` keywords (`mold`, `molded`, `moldy`, `spoiled`, `stale`, `soured`, `panis`, `reheated`, `opened`, `day old`), and added 1-tap quick-pick disposal reason chips (`Moldy`, `Spoiled`, `Past date`, `Leftover`, `Damaged`) on the Discard sheet.
  - Added `evaluateItemContext()` + `ItemContextBanner` (clarifying expirable non-food items vs. gentle non-blocking advisory for durable objects like `chair` or `phone`), plus hover/long-press `Tooltip`s and 1-tap `?` guide dialogs for all 10 categories and 3 storage locations (`Pantry`, `Fridge`, `Freezer`).
- **3. Time-based auto-categorization (`lib/domain/auto_leftover_rules.dart`, `lib/data/auto_leftover_preferences.dart`, `lib/data/apply_auto_leftover_categories.dart`, `lib/app_shell.dart`):**
  - Added `evaluateAutoLeftover()` (1-day threshold for cooked rice/viands/soups/opened milk; 2-day threshold for liquid milk/dairy drinks/bread/pastries/perishables; excludes Freezer, depleted items, Non-Food, dry/uncooked pantry rice, and manually dismissed batches).
  - Logs transparent `batch_edits` audit entries when auto-tagging, respects manual removal of `'Leftovers & Prepared'` via `auto_leftover_dismissed = 1`, and exposes an **`Auto-tag aging perishables`** toggle under **More**.
- **4. Add Groceries local drafting & crash-safe auto-save (`lib/domain/draft/grocery_draft_models.dart`, `lib/data/draft/grocery_draft_storage.dart`, `lib/widgets/draft/draft_exit_dialog.dart`, `lib/add_groceries_dialog.dart`, `lib/inventory_screen.dart`):**
  - Replaced the `X` close button with a Back arrow + `PopScope` guard opening a 3-choice prompt (**`Save draft` / `Discard` / `Keep editing`**) when unsaved rows exist; added 10-second dirty-checked auto-save + `WidgetsBindingObserver` pause/background save into `grocery_drafts` and `grocery_draft_photos`, a `"Draft saved"` badge, an `Add groceries (Draft)` FAB indicator, and a **`Resume draft` / `Start fresh`** prompt on reopen.
- **5. OCR manual image cropping & offline parser upgrades (`lib/ocr/crop_scan_image_screen.dart`, `lib/ocr/write_temp_scan_image*.dart`, `lib/domain/ocr/parse_quantity_unit.dart`, `lib/domain/ocr/parse_printed_date.dart`, `lib/domain/ocr/parse_food_name.dart`, `lib/domain/ocr/ocr_models.dart`, `lib/domain/ocr/merge_ocr_scans.dart`, `lib/ocr/ocr_service.dart`, `lib/ocr/mlkit_ocr_service_io.dart`, `lib/ocr/scan_label_screen.dart`):**
  - Added pure-Flutter interactive `CropScanImageScreen` (`Crop & scan` or `Use full image`, working on both Android and Web with conditional temp-file writing isolated from Web builds).
  - Added dot-matrix digit-typo repair (`O`→`0`, `I`/`l`/`|`→`1`), space-separated dates, cued compact numeric dates (`EXP 20261215`, `BB 151226`), ML Kit line-height + keyword-scored `parseFoodNameCandidates()` with tappable candidate chips, and `parseQuantityFromOcr()` net weight/volume/count prefill.
- **6. SQLite schema v10 → v11 & backup compatibility (`lib/data/migrate_v11_multicategory_and_drafts.dart`, `lib/data/inventory_database.dart`, `lib/domain/backup/*`, `lib/data/backup/*`):**
  - Non-destructively migrated `batches.category` and `batch_edits.old_category`/`new_category` to JSON arrays, added `auto_leftover_dismissed`, created `grocery_drafts` + `grocery_draft_photos`, and preserved backward-compatible import for legacy v9/v10 single-`category` JSON backups.
- **Causes of errors caught & fixed during verification:**
  1. `BatchDraft` initially declared both `static const categories = FoodCategory.all` and instance field `final List<String> categories`, causing a Dart name collision; removed the redundant static field since `FoodCategory.all` is canonical.
  2. `FoodPhoto.bytes` returns a defensive copy (`Uint8List.fromList(_bytes)`), so `!identical(croppedBytes, activePhoto.bytes)` in `ScanLabelScreen` always evaluated to `true` on `Use full image`; replaced with `FoodPhoto(croppedBytes).sameAs(activePhoto)`.
  3. `CropScanImageScreen` initially rendered `CircularProgressIndicator` while `ui.instantiateImageCodec` awaited an engine thread under `FakeAsync`, timing out `pumpAndSettle()` in widget tests; replaced with static `'Preparing crop…'` text and paused `_busy` while the crop route is open.
- **Verification (`test/multicategory_and_context_test.dart`, `test/auto_leftover_test.dart`, `test/grocery_draft_test.dart`, `test/ocr_experiment_test.dart`, `test/category_and_decimal_test.dart`, `test/inventory_test.dart`):**
  - `flutter analyze` passed (`No issues found!`).
  - `flutter test -j 1` passed (**151/151 tests passing**).

## 2026-11-29 (19:16 +08:00)

- **Reason for change:** User requested rebuilding the Web App and Android release APKs after adding `flutter_colorpicker` 2D Saturation × Brightness picker and `DynamicSchemeVariant.fidelity`.
- **Web deployment (`build/web`, Firebase Hosting `freshkeep-app-94c9e`):**
  - Rebuilt release web bundle (`flutter build web --release --no-pub`, `151.0s`, Wasm dry run succeeded) and deployed 42 files to `https://freshkeep-app-94c9e.web.app`.
  - Verified live HTTP `200 OK` on `/` (`text/html; charset=utf-8`) and `/sqlite3.wasm` (`application/wasm`).
- **Android release APKs (`build/app/outputs/flutter-apk/`):**
  - Rebuilt split-ABI release APKs (`flutter build apk --release --split-per-abi`, `297.3s`): `app-armeabi-v7a-release.apk` (`27.8 MB`), `app-arm64-v8a-release.apk` (`34.3 MB`), and `app-x86_64-release.apk` (`36.2 MB`).

## 2026-11-29 (19:01 +08:00)

- **Reason for change:** User asked to include true Saturation reflection and switch the custom color picker to a dedicated 2D visual third-party color picker.
- **Dependencies (`pubspec.yaml`):** Added `flutter_colorpicker: ^1.1.0` for an offline 2D Saturation × Brightness + Hue picker with `#RRGGBB` hex input.
- **Theme fidelity (`lib/theme/build_freshkeep_theme.dart`):** Configured `ColorScheme.fromSeed` with `dynamicSchemeVariant: DynamicSchemeVariant.fidelity` so user-picked Saturation & Brightness directly influence banner/button vibrancy while keeping readable Material 3 text contrast in Light and Dark modes.
- **2D popup picker (`lib/widgets/theme/custom_color_picker_dialog.dart`, `lib/widgets/theme/custom_color_picker_card.dart`):** Replaced the basic sliders with a `Customize color` card (showing active Hex, Saturation %, and Brightness %) opening `showCustomColorPickerDialog()` using `ColorPicker(paletteType: PaletteType.hsvWithHue, hexInputBar: true, enableAlpha: false)`.
- **Tests (`test/theme_customization_test.dart`):** Added saturation fidelity assertion and verified 2D dialog hex entry, `Apply`, persistence, and reset flows.

## 2026-11-29 (18:49 +08:00)

- **Reason for change:** User published the updated `34.3 MB` `arm64-v8a` APK and `36.2 MB` `x86_64` tablet APK to GitHub Releases (`v1.0.0`).
- **Landing page (`docs/index.html`):** Updated Android APK size labels to `34.3 MB` and added the `Tablet / x86_64 APK (36.2 MB)` direct GitHub Release download button.

## 2026-11-29 (18:43 +08:00)

- **Reason for change:** User requested redeploying the Firebase Web App and rebuilding the split-ABI Android release APKs with the new customizable theme colors and Light / Dark / System mode feature.
- **Web deployment (`build/web`, Firebase Hosting `freshkeep-app-94c9e`):**
  - Rebuilt release web bundle (`flutter build web --release --no-pub`, `148.6s`, Wasm dry run succeeded) and deployed 42 files to `https://freshkeep-app-94c9e.web.app`.
  - Verified live HTTP `200 OK` on `/` (`text/html; charset=utf-8`) and `/sqlite3.wasm` (`application/wasm`).
- **Android release APKs (`build/app/outputs/flutter-apk/`):**
  - Built split-ABI release APKs (`flutter build apk --release --split-per-abi`, `371.0s`): `app-armeabi-v7a-release.apk` (`27.8 MB`), `app-arm64-v8a-release.apk` (`34.3 MB`), and `app-x86_64-release.apk` (`36.2 MB`).

## 2026-11-29 (18:15 +08:00)

- **Reason for change:** User requested customizable app theme colors (with both curated color presets and custom color sliders) plus Light / Dark / System mode based on participant feedback.
- **Domain & theme builder (`lib/domain/app_theme_preset.dart`, `lib/domain/app_theme_settings.dart`, `lib/domain/parse_theme_seed_color.dart`, `lib/theme/build_freshkeep_theme.dart`, `lib/theme/theme_controller.dart`):**
  - Added 8 WCAG-friendly curated palettes (`Botanical Green` default `#28664B`, `Ocean Blue`, `Sakura Rose`, `Lavender Plum`, `Sunset Coral`, `Honey Amber`, `Teal Mint`, and `Slate Graphite`) and HSL-derived custom seed generation (`0°–359°` hue, `20%–90%` vibrancy at balanced lightness `0.36`).
  - Added Material 3 Light and Soft Material 3 Dark theme builders plus `ThemeController` reacting automatically across restarts and Replace backup restores.
- **Persistence & notifications (`lib/data/theme_preferences.dart`, `lib/data/inventory_database.dart`, `lib/reminders/notification_service.dart`, `lib/reminders/reminder_controller.dart`):**
  - Persisted `'theme_color'` and `'theme_mode'` in the existing `app_preferences` SQLite table with zero schema migration (stays at `v10`, automatically backed up & restored by Local JSON Backup).
  - Wired `NotificationService.setAccentColor()` and `ReminderController.updateAccentColor()` so Android expiry reminders pick up the user's selected accent color.
- **Appearance UI & theme adaptation (`lib/appearance_screen.dart`, `lib/widgets/theme/theme_preview_card.dart`, `lib/widgets/theme/custom_color_picker_card.dart`, `lib/main.dart`, `lib/app_shell.dart`, `lib/report_screen.dart`, `lib/intro/*`, `lib/widgets/dashboard/*`, `lib/widgets/waste/waste_entry_card.dart`, `lib/widgets/batch_date_label.dart`, `lib/widgets/toast/freshkeep_toast_card.dart`):**
  - Added **Appearance & theme** screen accessible from both **Dashboard** (`Icons.palette_outlined`) and **More → Appearance & theme**, featuring Live preview, Light/Dark/System selector, 8 presets, custom hue/vibrancy sliders, and Reset to FreshKeep Green.
  - Replaced hardcoded brand colors with `Theme.of(context).colorScheme` and adapted Dark Mode contrast while keeping food-safety urgency badges and waste red semantically clear.
- **Tests (`test/theme_customization_test.dart`, `test/batch_edit_test.dart`, `test/reminder_test.dart`):**
  - Added tests covering preset/hex/HSL parsing, SQLite `app_preferences` persistence, JSON backup round-trip, notification accent forwarding, and `AppearanceScreen` interactions.

## 2026-11-29 (17:18 +08:00)

- **Reason for change:** User published the updated `34.13 MB` `arm64-v8a` release APK to GitHub Releases (`v1.0.0`).
- **Landing page (`docs/index.html`):** Switched the primary Android download button to the direct GitHub Release asset URL (`https://github.com/AiruxPH/FreshKeep/releases/download/v1.0.0/app-arm64-v8a-release.apk`) and kept the Google Drive link as a secondary backup mirror.

## 2026-11-29 (17:06 +08:00)

- **Reason for change:** Rebuilt split-ABI Android release APKs and Flutter Web with schema v10 reminder cadence, rich Android notifications, and consistent `"Expiry date"` wording, and attempted hosting `.apk` directly on Firebase Hosting.
- **Cause of Firebase `.apk` upload failure:** `firebase deploy --only hosting` returned `HTTP Error: 400 — Executable files are forbidden on the Spark billing plan` because Firebase's free Spark tier blocks `.apk` and executable uploads.
- **Resolution & verification (`firebase.json`, `docs/index.html`, `build/app/outputs/flutter-apk/`):**
  - Rebuilt split-ABI release APKs (`flutter build apk --release --split-per-abi`, `356.3s`: `app-arm64-v8a-release.apk` **34.13 MB**, `app-armeabi-v7a-release.apk` **27.57 MB**, `app-x86_64-release.apk` **36.05 MB**).
  - Removed the staged `build/web/downloads/` folder and `/downloads/*.apk` rule from `firebase.json`, redeployed Flutter Web cleanly to `https://freshkeep-app-94c9e.web.app`, and restored the working Google Drive download link in `docs/index.html`.

## 2026-11-29 (16:45 +08:00)

- **Reason for change:** User reported from physical-phone testing that Android notifications (`Review Food / Printed date: ...`) lacked urgency, quantity, and storage context, wanted flexible reminder timing/cadence (e.g., 1–2 weeks daily or single alert before expiry), and preferred `"Expiry date"` over `"Printed date"` across UI labels.
- **Rich Android notifications (`lib/domain/format_reminder_notification.dart`, `lib/reminders/notification_service.dart`, `lib/reminder_screen.dart`):**
  - Added `formatReminderTitle()` (e.g., `Eggs expires today`, `Eggs expires today at 14:30`, `Eggs expires tomorrow`, `Eggs expires in 1 week`) and `formatReminderBody()` (`6 pieces left · Fridge · Expiry date: 2026-11-28`) so multiple batches are clearly distinguishable.
  - Styled Android notifications with `#226345` brand green icon accent, `BigTextStyleInformation`, `freshkeep_expiry_alerts` grouping, and a 64-alarm scheduling cap, and synced the in-app Upcoming Alerts preview in `ReminderScreen` to display the exact same messages.
- **Flexible reminder lead window & frequency (`lib/domain/reminder.dart`, `lib/data/migrate_v10_reminder_options.dart`, `lib/data/inventory_database.dart`, `lib/domain/backup/*`):**
  - Expanded lead windows to `1 day`, `3 days`, `1 week (7 days)`, and `2 weeks (14 days)` and added `ReminderFrequency` (`daily`, `startAndExpiry`, `leadOnly`), widening notification IDs to `batch.id * 16 + lead` to prevent collisions.
  - Bumped SQLite `schemaVersion` from `9` to `10` with non-destructive `migrateToV10ReminderOptions()` preserving existing reminder rows and updated JSON backup serialization/parsing/validation (with v9 backward compatibility).
- **Consistent `"Expiry date"` wording (`lib/add_groceries_dialog.dart`, `lib/edit_batch_dialog.dart`, `lib/widgets/batch_date_label.dart`, `lib/batch_details_screen.dart`, `lib/inventory_screen.dart`, `lib/widgets/guidance/batch_guidance_card.dart`, `lib/widgets/ocr/ocr_date_review_card.dart`, `lib/intro/onboarding_screen.dart`):**
  - Updated `"Add printed date"` / `"Printed date"` UI labels to `"Add expiry date"` / `"Expiry date"` while preserving `"Suggested date (guidance)"` and truthful non-freshness tooltips.
- **Verification (`test/date_status_test.dart`, `test/reminder_test.dart`):** Updated label assertions and added tests for notification formatting, 1-/2-week lead windows, all 3 frequency modes, `v9 → v10` migration, backup round-trip, and `ReminderScreen` controls.

## 2026-11-29 (15:53 +08:00)

- **Reason for change:** User reported from web testing that the floating `"Category"` label inside `Storage & date` on `AddGroceriesScreen` was clipped along the top edge.
- **Cause of visual bug:** Material 3 `OutlineInputBorder` floating labels sit above the input box border and were clipped by `ExpansionTile`'s internal `ClipRect` when `childrenPadding` had `top: 0`.
- **UI fixes (`lib/add_groceries_dialog.dart`, `lib/inventory_screen.dart`, `lib/widgets/waste/waste_filters_bar.dart`):**
  - Updated `childrenPadding` top inset from `0` to `10` on the `ExpansionTile` sections in `AddGroceriesScreen` (`Storage & date`), `InventoryScreen` (`Filters and sort`), and `WasteFiltersBar` (`Filters and sort`) so `"Category"`, `"Storage filter"`, and `"Unit filter"` floating labels display cleanly without clipping.

## 2026-11-29 (15:45 +08:00)

- **Reason for change:** User created dedicated Firebase project `freshkeep-app-94c9e` (`freshkeep-app`) for testing FreshKeep on iPhone Safari and desktop browsers without building a native iOS release.
- **Firebase Hosting deploy & landing page update (`.firebaserc`, `docs/index.html`):**
  - Linked `.firebaserc` default project to `freshkeep-app-94c9e`.
  - Built release Flutter Web bundle (`flutter build web --release --no-pub`, `130.6s`, Wasm dry run passing) and deployed 42 files to Firebase Hosting (`https://freshkeep-app-94c9e.web.app`).
  - Added the `Open FreshKeep Web App` card (linking to `https://freshkeep-app-94c9e.web.app`) and iPhone Safari *Add to Home Screen* / web-notice instructions to `docs/index.html`.

## 2026-11-29 (15:35 +08:00)

- **Reason for change:** User requested setting up Firebase Hosting for browser/iPhone Safari testing without building a native iOS release.
- **Firebase Hosting & iOS Safari PWA config (`firebase.json`, `web/index.html`):**
  - Added `firebase.json` serving `build/web` with SPA rewrites, `no-cache` headers for `index.html`/`flutter_bootstrap.js`, and explicit `application/wasm` headers for `sqlite3.wasm`.
  - Updated `web/index.html` with `viewport-fit=cover`, `theme-color` (`#226345`), and `apple-mobile-web-app-capable` tags for clean iOS Safari Add-to-Home-Screen presentation.

## 2026-11-26 (10:30 +08:00)

- **Reason for change:** User provided the Google Forms evaluation link and noted optional consented documentation photos for participant testing.
- **GitHub Pages & checklist (`docs/index.html`, `plans/IMRAD Paper and Survey Revision Checklist.md`):**
  - Updated Section 4 of `docs/index.html` to include the `Open Google Form Survey` button (alongside printed sheet fallback) and an explicit voluntary photo-consent notice for academic documentation.
  - Recorded the Google Form link and the consented documentation-photo note inside `plans/IMRAD Paper and Survey Revision Checklist.md`.

## 2026-11-26 (09:45 +08:00)

- **Reason for change:** Created a lightweight static GitHub Pages distribution landing page (`docs/`) so student evaluation participants can download the `34.1 MB` `arm64-v8a` release APK from Google Drive and follow the evaluation tasks before completing the printed questionnaire.
- **GitHub Pages site (`docs/index.html`, `docs/styles.css`, `docs/icon.png`, `docs/.nojekyll`):**
  - Added a mobile-first download page styled with FreshKeep's `#226345` botanical theme and dark-mode support, featuring direct Google Drive download + fallback links, Google Drive virus-scan/unknown-sources Android install guide, interactive participant task checklist, printed questionnaire reminder, and offline/privacy notice.

## 2026-11-26 (09:30 +08:00)

- **Reason for change:** Recorded a persistent checklist of agreed questionnaire adjustments (`Freshkeep_-_questionnaire_polished (1).docx`, 5-point Likert scale without `N/O` and keeping `Participant name` with anonymization in reporting) and IMRAD manuscript conversion tasks (`FreshKeep_Research_Proposal(IMRAD).docx`).
- **Documentation (`plans/IMRAD Paper and Survey Revision Checklist.md`):** Created structured checklist covering survey wording fixes, exact implemented build specs (Flutter `3.47.2`, Dart `3.13.2`, schema `v9`, `121/121` passing tests, `R1–R55`), packaging-label OCR rationale, ethics/scoring alignment, and Results/Discussion placeholders.

## 2026-11-26 (00:25 +08:00)

- **Reason for change:** Resolved 4 additional edge cases identified during secondary QA review (plural/corned-beef food matching, narrow/2× text overflow risk in `CategoryRecommendationBanner`, future starting dates in storage-guidance calculations, and 2-digit `EXP MM/YY` packaging prints in OCR).
- **Plural & compound food matching (`lib/domain/suggest_food_category.dart`):** Added curated plural forms (`bananas`, `tomatoes`, `mangoes`, etc.) and mapped `'corned beef'` to `Canned & Dry` ahead of `Meat & Seafood`.
- **Overflow-safe recommendation banner (`lib/widgets/category_recommendation_banner.dart`):** Stacked warning text above a right-aligned action button in a `Column` so long labels such as `Use Condiments & Sauces` render cleanly at 2× font scale on narrow phones.
- **Guidance starting-date cap (`lib/widgets/guidance/apply_guidance_sheet.dart`):** Capped `showDatePicker.lastDate` to today (preserving an existing saved date only if already later) so starting events cannot accidentally be set in the future.
- **Cued 2-digit `MM/YY` OCR support (`lib/domain/ocr/parse_printed_date.dart`):** Added `_monthYearShortNumericRegex` requiring an active expiry cue (`EXP`, `BB`, `BEST BEFORE`) and year `20..50` to emit an explicit month-only confirmation candidate while ignoring uncued `MM/YY` strings.
- **Verification (`test/category_and_decimal_test.dart`, `test/ocr_experiment_test.dart`):** Added unit and 2×-text widget coverage, plus `flutter analyze` and `flutter test -j 1`.

## 2026-11-26 (00:08 +08:00)

- **Reason for change:** Hardened edge cases identified during code review and added offline context-aware food-to-category recommendations with mismatch warnings so items stay accurately categorized without blocking manual overrides.
- **Three edge-case fixes (`lib/domain/quantity/validate_quantity.dart`, `lib/domain/backup/validate_backup.dart`, `lib/domain/date_status.dart`):**
  - Updated `parseQuantityInput()` regex to accept leading-dot decimal entries (e.g., `.5` → `0.5`, `.25` → `0.25`) for `g` and `mL` while still keeping `pieces` whole integers.
  - Added per-unit delta validation inside `validateBackup()` so hand-edited JSON backups cannot apply fractional event deltas to `pieces` batches or >2 decimal places to `g`/`mL` batches.
  - Updated `hoursLeftLabel()` to return `'<1m left'` instead of `'0m left'` when fewer than 60 seconds remain.
- **Context-aware category recommendations & mismatch guard (`lib/domain/suggest_food_category.dart`, `lib/widgets/category_recommendation_banner.dart`, `lib/add_groceries_dialog.dart`, `lib/edit_batch_dialog.dart`):**
  - Added standalone prioritized keyword/phrase matcher `suggestFoodCategory()` and `categoryMismatchWarning()` (prioritizing `Leftovers & Prepared`, `Condiments & Sauces`, `Canned & Dry`, and `Beverages` ahead of base ingredients so `"Cooked rice"`, `"Soy milk"`, `"Soy sauce"`, and `"Canned tuna"` classify accurately).
  - Auto-selects the suggested category as the user types or scans a label in `AddGroceriesScreen` until manually overridden, and renders a 1-tap `CategoryRecommendationBanner` in both `AddGroceriesScreen` and `EditBatchDialog` whenever the selected category conflicts with a known food suggestion.
- **Verification (`test/category_and_decimal_test.dart`):** Added domain, backup, and widget tests covering `.5` input parsing, backup event-delta unit validation, `<1m left`, compound-name category priority, auto-selection, and the 1-tap mismatch banner.

## 2026-11-25 (21:43 +08:00)

- **Reason for change:** User approved the scope audit & remaining tasks plan to close the two small proposal-vs-implementation gaps (curated food categories + category search/filter, and decimal quantities for measured units `g`/`mL`), reconcile stale repo documentation, silence the JDK 25 Gradle launcher warning, and build smaller `--split-per-abi` release APKs (while deferring the optional in-app update checker).
- **Food categories & category search (`lib/domain/food_category.dart`, `lib/domain/batch.dart`, `lib/domain/inventory_query.dart`, `lib/add_groceries_dialog.dart`, `lib/edit_batch_dialog.dart`, `lib/inventory_screen.dart`, `lib/batch_details_screen.dart`, `lib/guidance_screen.dart`):**
  - Added curated offline `FoodCategory.all` (`Produce`, `Meat & Seafood`, `Dairy & Eggs`, `Grains & Bakery`, `Canned & Dry`, `Beverages`, `Leftovers & Prepared`, `Condiments & Sauces`, `Other`, default `'Other'`).
  - Wired category selection into `AddGroceriesScreen` and `EditBatchDialog`, category display onto inventory cards and batch details, before/after category audit lines in Details history, category preservation when applying/clearing guidance, and category search + dedicated `Category filter` dropdown in `InventoryScreen`.
- **Exact 2-decimal measured units (`lib/domain/quantity/quantity_math.dart`, `lib/domain/quantity/validate_quantity.dart`, `lib/domain/quantity/format_quantity.dart`, `lib/domain/stock_event.dart`, `lib/domain/inventory_report.dart`, `lib/domain/waste_query.dart`, `lib/domain/recent_stock_action.dart`, `lib/stock_action_dialog.dart`, `lib/widgets/dashboard/unit_breakdown_card.dart`):**
  - Sliced exact hundredths arithmetic (`toScaledUnits`, `fromScaledUnits`, `normalizeQuantity`, `subtractQuantities`), per-unit validation (`pieces` strictly whole integers; `g` and `mL` up to 2 decimal places), and clean formatting (stripping trailing `.0`) into standalone files so subtraction, depletion (`1.5 - 0.3 - 1.2 == 0`), undo, and dashboard/waste unit totals never suffer floating-point drift.
- **SQLite schema v8 → v9 & JSON backup compatibility (`lib/data/migrate_v9_categories_and_decimals.dart`, `lib/data/inventory_database.dart`, `lib/domain/backup/*`, `lib/data/backup/*`):**
  - Bumped `schemaVersion` to `9`, rebuilding `batches` (`category TEXT NOT NULL DEFAULT 'Other'`, `starting_qty REAL`) and `events` (`delta REAL`) atomically with `PRAGMA foreign_keys = OFF` outside the transaction and recreating append-only triggers, plus idempotently adding `old_category` / `new_category` to `batch_edits`.
  - Updated JSON backup export/import/validation to round-trip categories and decimal quantities while defaulting missing `category` fields from older v8 backups to `'Other'`.
- **Gradle wrapper & documentation hygiene (`android/gradlew.bat`, `android/gradlew`, `plans/Remaining Work and Recommendations.md`, `plans/Core Feature Checklist.md`, `plans/Requirement Traceability and Evaluation.md`, `README.md`):**
  - Added `--enable-native-access=ALL-UNNAMED` to `DEFAULT_JVM_OPTS` in `gradlew.bat` and `gradlew` to silence the JDK 25 `java.lang.System::load` restricted-method warning.
  - Reconciled stale checkboxes for `R47` (camera capture) and `R49` (calculated guidance) and added Milestone 15 (`R54–R55`).
- **Causes of errors caught & fixed during verification:**
  1. Legacy v4–v7 migration tests seed databases by running `onCreate` at the latest schema before lowering `PRAGMA user_version`, causing `duplicate column name: old_category` on `ALTER TABLE batch_edits`; fixed by inspecting `PRAGMA table_info(batch_edits)` in `migrateToV9CategoriesAndDecimals()` before adding the columns.
  2. `Category` `DropdownButtonFormField` in `AddGroceriesScreen` (and `EditBatchDialog`) lacked `isExpanded: true`, causing a narrow-screen `RenderFlex` overflow in `test/ocr_experiment_test.dart`; fixed by setting `isExpanded: true`.
  3. Updated `test/report_test.dart` fold accumulator from `int` to `double`, and added `ensureVisible` / collapsing `Filters and sort` in `test/category_and_decimal_test.dart` so off-screen dropdowns and filtered cards sit inside the test viewport.
- **Verification:** `flutter analyze` passed (`No issues found!`), `flutter test -j 1` passed (**119/119 tests passing**, including `test/category_and_decimal_test.dart`), `flutter build apk --release --split-per-abi` succeeded cleanly without the JDK 25 native-access warning (`app-arm64-v8a-release.apk`: **34.13 MB**, `app-armeabi-v7a-release.apk`: **27.54 MB**, `app-x86_64-release.apk`: **35.99 MB** — down from `90.44 MB` universal), and `flutter build web --no-pub` succeeded (`build/web`, Wasm dry run passing).

## 2026-11-21 (17:45 +08:00)

- **Reason for change:** Project pushed to `https://github.com/AiruxPH/FreshKeep`; user requested implementing both optional extras: offline **Local JSON Backup (export/import)** and the separate **On-Device ML Kit OCR Experiment**.
- **Dependencies & release shrinker config (`pubspec.yaml`, `android/app/proguard-rules.pro`, `android/app/build.gradle.kts`):**
  - Pinned `file_picker: 13.4.0` and `google_mlkit_text_recognition: 1.0.3` in `pubspec.yaml`.
  - Added `android/app/proguard-rules.pro` and wired it into `buildTypes.release` in `android/app/build.gradle.kts` to retain ML Kit classes and ignore `compileOnly` optional non-Latin script warnings under R8.
- **Workstream 1 — Local JSON Backup (`lib/domain/backup/*`, `lib/data/backup/*`, `lib/backup/backup_file_io.dart`, `lib/widgets/backup/*`, `lib/backup_screen.dart`, `lib/data/inventory_database.dart`):**
  - Added pure-Dart versioned JSON backup models, deterministic filenames (`buildBackupFilename`), serializer, strict parser (`parseBackup`), and domain-invariant validator (`validateBackup` enforcing batch rules, 5 MB base64 photo caps, event conservation, unique `reversesId` links, audit validity, and reminder settings).
  - Implemented transactional `exportBackup` and atomic `importBackup` with two explicit modes: **Merge** (remaps batch IDs, events, `reverses_id` links, edits, and photos without touching existing data or reminder settings) and **Replace** (drops and immediately recreates the append-only triggers on `events` and `batch_edits` inside the same transaction while preserving `onboarding_completed`).
  - Added platform-safe `FilePicker.saveFile` / `FilePicker.pickFile` wrapper (using `FileType.any` on Android so `.json` files stay selectable), photo-inclusion toggle, 2 MB clipboard guard, JSON paste dialog, and pre-import preview/mode confirmation dialog (`showImportPreviewDialog`).
- **Workstream 2 — Separate ML Kit OCR Experiment (`lib/domain/ocr/*`, `lib/ocr/*`, `lib/widgets/ocr/*`, `lib/add_groceries_dialog.dart`, `lib/app_shell.dart`):**
  - Added pure-Dart label parsers (`parsePrintedDate`, `parseFoodName`, `mergeOcrScans`) supporting multi-photo single-item scans (e.g. front label name + back/lid expiration date), multi-line cue inheritance (`BEST BEFORE` on prior line), exclusion of manufacturing dates (`MFG`/`MFD`/`PROD`/`PKD`), strict calendar checks, explicit confirmation chips for ambiguous numeric (`DD/MM` vs `MM/DD`) and month-only dates, and transparent unknown dates when missing or unreadable.
  - Isolated `google_mlkit_text_recognition` (`TextRecognizer` / `InputImage`) behind a conditional import (`lib/ocr/mlkit_ocr_service_io.dart` on mobile vs web-safe `lib/ocr/mlkit_ocr_service_stub.dart`) with an honest `SampleOcrService` for web/desktop draft-review testing without claiming real image recognition.
  - Built `ScanLabelScreen` with manual-edit preservation across additional scans, non-blocking OCR error recovery, raw OCR log viewer, and draft-only handoff into `AddGroceriesScreen` (`Scan label (beta)` button and **More → Tools & experiments**).
- **Causes of errors caught & fixed during implementation/verification:**
  1. Removed an unnecessary `dart:typed_data` import flagged by `flutter analyze` in `lib/backup/backup_file_io.dart`.
  2. Fixed a bug in `lib/domain/ocr/parse_printed_date.dart` where `*` before the year group in `_monthNameDayRegex` allowed `'BEST BEFORE NOV 2026'` to match `'Nov 20, 2026'` instead of month-only `'2026-11-30'`, and claimed invalid 3-part date spans (`30/02/2027`) so invalid dates cannot fall back into `MM/YYYY` matches.
  3. Switched `_more()` (`lib/app_shell.dart`), `BackupScreen`, and `ScanLabelScreen` from lazy `ListView` to `SingleChildScrollView` + `Column` so below-fold controls render cleanly in scroll/accessibility flows, and updated sample-mode widget tests in `test/ocr_experiment_test.dart` to pass `SampleOcrService()` explicitly (since `flutter_test` emulates `TargetPlatform.android` by default).
- **Verification:** `dart:io` / `google_mlkit` imports confirmed isolated to `lib/ocr/mlkit_ocr_service_io.dart`, `flutter analyze` passed (`No issues found!`), and `flutter test -j 1` passed (**110/110 tests passing**, including `test/backup_test.dart` and `test/ocr_experiment_test.dart`).

## 2026-11-21 (16:48 +08:00)

- **Reason for change:** User reported three findings from phone testing: (1) notifications failed in the release build even when enabled in Android phone settings, (2) the intro screen should act as first-open-only onboarding with a separate splash screen shown on every launch, and (3) Dashboard needed richer visual presentation while Waste Log needed search and filter controls.
- **Root cause of Android release notification failure:** `build/app/outputs/mapping/release/resources.txt` line 136 confirmed R8 resource shrinking removed `drawable:ic_stat_freshkeep` (`is not reachable`) because Dart only references `'ic_stat_freshkeep'` dynamically by name. At runtime in release APKs, `FlutterLocalNotificationsPlugin.initialize()` threw `invalid_icon`, triggering `ReminderScreen` and `ReminderController`'s generic sync/permission error messages even when OS permissions were granted.
- **Notification fix & timezone hardening (`android/app/src/main/res/raw/keep.xml`, `lib/reminders/resolve_local_timezone.dart`, `lib/reminders/notification_service.dart`, `lib/reminder_screen.dart`):**
  - Added `keep.xml` retaining `@drawable/ic_stat_freshkeep`, `@drawable/launch_background`, `@mipmap/ic_launcher`, and `@mipmap/ic_launcher_foreground` during R8 shrinking.
  - Added `resolveLocalTimezone()` with UTC-offset fallback for non-standard device timezone IDs.
  - Checked `areNotificationsEnabled()` before `requestNotificationsPermission()`, added explicit `icon: 'ic_stat_freshkeep'` + high channel importance/priority, implemented `openSettings()`, and surfaced an `Open notification settings` shortcut and accurate error text in `ReminderScreen`.
- **Splash screen & first-open-only onboarding (`android/app/src/main/res/drawable*/launch_background.xml`, `lib/data/inventory_database.dart`, `lib/intro/*`, `lib/main.dart`):**
  - Branded Android native `launch_background.xml` with `@color/ic_launcher_background` (`#226345`) and `@drawable/ic_stat_freshkeep`.
  - Bumped database `schemaVersion` from 7 to 8, adding `app_preferences` (`hasCompletedOnboarding()` / `markOnboardingCompleted()`).
  - Created `SplashScreen`, renamed/upgraded `OnboardingScreen` (preserving `IntroScreen` typedef), and updated `FreshKeepEntryGate` + `main()` so every launch shows `SplashScreen` while `OnboardingScreen` only shows on the first launch until dismissed.
- **Dashboard redesign & Waste Log search/filter/sort (`lib/domain/dashboard_summary.dart`, `lib/domain/waste_query.dart`, `lib/widgets/dashboard/*`, `lib/widgets/waste/*`, `lib/widgets/local_day_scope.dart`, `lib/report_screen.dart`):**
  - Added `DashboardSummary` and sliced Dashboard cards (`DashboardHeroCard`, `DashboardStatGrid`, `DateAttentionCard`, `UnitBreakdownCard`, `TopWasteReasonsCard`).
  - Added `queryWasteLog()`, `distinctWasteReasons()`, `wasteTotalsByUnit()`, `WasteFiltersBar`, and `WasteEntryCard` supporting search by food/reason, unit/reason/date-range filters, 4 sort modes, filtered unit totals, and recoverable no-match reset.
  - Added `LocalDayScope.maybeOf()` so `ReportScreen` stays safe when mounted standalone.
- **Causes of errors fixed during verification:**
  1. `timezone` 0.11.2 defines `TimeZone.offset` as a `Duration` rather than an `int`; updated `resolveLocalTimezone()` to compare `.offset.inMilliseconds`.
  2. `ReportScreen` switched from lazy `ListView` to `SingleChildScrollView` + `Column` so all redesigned Dashboard cards exist in the widget tree immediately for existing and new report assertions.
  3. Updated `test/intro_and_toast_test.dart` to test `FreshKeepEntryGate` with `NativeDatabase.memory()` inside `FakeAsync` widget tests (avoiding Drift background-isolate deadlocks) while keeping real file-reopen persistence in the `v7 → v8` migration test, and updated `test/dashboard_and_waste_query_test.dart` to expect newest-first waste ordering and scroll `Reset filters` into view.
- **Verification:** XML validation (`keep.xml`, `launch_background.xml`) passed, `flutter analyze` passed (`No issues found!`), and `flutter test -j 1` passed (**93/93 tests passing**).

## 2026-11-21 (16:12 +08:00)

- **Reason for change:** Because Use/Discard quick-action toasts now auto-dismiss after 4 seconds, the user requested a persistent alternative way to undo actions (especially for depleted batches that leave the default `"In stock"` view).
- **Persistent recent-undo sheet (`lib/domain/recent_stock_action.dart`, `lib/data/inventory_database.dart`, `lib/widgets/recent_undo_sheet.dart`, `lib/inventory_screen.dart`):**
  - Created `RecentStockAction` domain model summarizing unreversed `consume`, `dispose`, and `correct` movements.
  - Added `InventoryDatabase.loadRecentUndoableEvents()` querying newest-first unreversed stock actions across all batches without any schema migration.
  - Created `showRecentUndoSheet` modal sheet displaying recent undoable actions with timestamps, optional reasons, and an `Undo` button that restores stock/waste via append-only `undoEvent()`, shows a confirmation toast, and immediately notifies `InventoryScreen` to refresh.
  - Added an `Undo recent action` `IconButton` in the `InventoryScreen` AppBar so undo remains reachable at any time alongside the 4-second toast shortcut and per-batch history screen.
- **Tests (`test/intro_and_toast_test.dart`):** Added database and end-to-end widget tests verifying `loadRecentUndoableEvents()` filtering and restoring a depleted batch via the AppBar Undo sheet after the toast has auto-dismissed.
- **Cause of error fixed during verification:** Adding the `Undo recent action` `IconButton` to `InventoryScreen`'s `AppBar.actions` caused a 35 px `RenderFlex` overflow at `textScaleFactor = 2.0` on 390 px phone width because `Text('FreshKeep')` inside the title `Row` was unflexed; wrapped it in `Flexible` with `TextOverflow.ellipsis`.
- **Verification:** `flutter analyze` (`No issues found!`) and `flutter test -j 1` (**88/88 tests passing**).

## 2026-11-21 (16:05 +08:00)

- **Reason for change:** User reported three issues/requests after testing the release APK on mobile: (1) bottom Use/Discard notifications did not disappear automatically, (2) remaining time labels like `"In 1–3 days"` should display actual remaining weeks/days/hours/minutes/seconds, and (3) app should open on an introductory welcome screen before entering the main dashboard/inventory.
- **Root cause of persistent notification bug:** Material 3 `SnackBar` with a `SnackBarAction` (`Undo`) persists on screen indefinitely until manually dismissed under Flutter 3.x / Android accessibility rules.
- **Auto-dismissing floating toast (`lib/widgets/toast/*`, `lib/inventory_screen.dart`, `lib/batch_details_screen.dart`, `lib/guidance_screen.dart`, `lib/reminder_screen.dart`, `lib/app_shell.dart`):**
  - Created standalone `toast_state.dart`, `freshkeep_toast_card.dart`, `toast_overlay_host.dart`, and `show_freshkeep_toast.dart`.
  - Replaced all `ScaffoldMessenger.showSnackBar` calls across the app with `showFreshKeepToast` (auto-dismisses after 4 s when an `Undo` action is present, 3 s otherwise, and supports tap-to-dismiss with guaranteed timer cancellation on dispose). Removed the redundant `ScaffoldMessenger` wrapper in `AppShell`.
- **Actual remaining-duration labels (`lib/domain/format_remaining_duration.dart`, `lib/domain/date_status.dart`, `lib/widgets/batch_date_label.dart`):**
  - Created `formatRemainingDuration()` scaling cleanly across weeks (`X week(s) Y day(s) left`), days (`X day(s) left`), hours (`X hour(s) Y min(s) left`), minutes (`X minute(s) left`), and seconds (`X second(s) left`), while keeping `Date unknown`, `Today` (when no clock time was entered), and `Past date` accurate.
  - Updated `dateStatus()` so any timed item less than 24 hours away (including across midnight) maps to `DateStatus.hoursLeft`, and wired `formatRemainingDuration()` into `BatchDateLabel`.
- **Opening intro screen (`lib/intro/*`, `lib/main.dart`, `pubspec.yaml`):**
  - Created `IntroFeatureTile`, `IntroScreen`, and `FreshKeepEntryGate`, registered `assets/icon/freshkeep_icon_master.png` in `pubspec.yaml`, and enabled `showIntro: true` in `main()` while defaulting `FreshKeepApp(showIntro: false)` to preserve existing app-shell tests.
- **Tests (`test/date_status_test.dart`, `test/intro_and_toast_test.dart`):** Updated label/cross-midnight assertions in `date_status_test.dart` and added unit + widget coverage for `formatRemainingDuration`, 4-second toast auto-dismissal & Undo, and `IntroScreen` navigation & 2.0x text scaling.
- **Cause of test fix during verification:** `test/intro_and_toast_test.dart` initially used `find.byType(TextFormField)` during the Discard action test, failing with `Too many elements` because the Discard form renders both quantity and reason fields; updated to `.first`.
- **Verification:** `flutter pub get`, `flutter analyze` (`No issues found!`), and `flutter test -j 1` (**86/86 tests passing**).

## 2026-11-21 (15:41 +08:00)

- **Reason for change:** User requested building the smaller Android release APK for on-device testing of the new schema v7, camera capture, launcher icon, and printed-time features.
- **Release APK build (`build/app/outputs/flutter-apk/app-release.apk`):**
  - Executed `flutter build apk --release` (using debug signing fallback since `android/key.properties` is not yet present).
  - First Gradle attempt failed transiently on `mergeReleaseNativeLibs` (`Permission denied: getsockopt` fetching Flutter release engine artifacts); Flutter's automatic retry succeeded (`275.5s`) and produced `build/app/outputs/flutter-apk/app-release.apk` (`58.97 MB`, built `2026-11-21 15:41:02 +08:00`).

## 2026-11-21 (15:18 +08:00)

- **Reason for change:** User approved all three follow-up enhancements: direct camera capture, a custom FreshKeep app launcher icon across Android and web, and calculated storage-guidance dates with explicit rule/condition/anchor confirmation.
- **Direct camera capture (`lib/widgets/photo_picker/*`, `lib/widgets/food_photo.dart`, `lib/add_groceries_dialog.dart`, `lib/edit_batch_dialog.dart`, `android/app/src/main/AndroidManifest.xml`):**
  - Sliced photo decoding, source picking, camera capture, and Android `retrieveLostData()` recovery into standalone helper files under `lib/widgets/photo_picker/`.
  - Added a `Take photo` button alongside the existing gallery chooser in `FoodPhotoEditor`, sharing 5 MB size checks, image-codec readability verification, and non-destructive cancellation/error handling.
  - Added `android.hardware.camera` (`required="false"`) and `<action android:name="android.media.action.IMAGE_CAPTURE" />` query to `AndroidManifest.xml`, and wired `recoverLostPhoto()` into entry/edit dialog startup.
- **Custom FreshKeep launcher icon (`assets/icon/freshkeep_icon_master.png`, `android/app/src/main/res/*`, `web/*`):**
  - Generated a flat botanical leaf-and-checkmark icon master (1024×1024 PNG) and derived all Android legacy mipmaps (`mdpi`–`xxxhdpi`), Android API 26+ adaptive foregrounds (`ic_launcher_foreground.png`), adaptive icon XML + sampled `#226345` background color (`colors.xml`, `mipmap-anydpi-v26/ic_launcher.xml`), `web/favicon.png`, and standard/maskable web app icons.
- **Calculated storage-guidance dates (`lib/domain/guidance/*`, `lib/widgets/guidance/*`, `lib/domain/storage_guidance.dart`, `lib/data/guidance_catalog.dart`, `lib/data/inventory_database.dart`, `lib/guidance_screen.dart`, `lib/batch_details_screen.dart`, `lib/edit_batch_dialog.dart`, `lib/widgets/batch_date_label.dart`, `lib/domain/inventory_query.dart`, `lib/domain/reminder.dart`):**
  - Added cited `minDays`, `maxDays`, and `defaultAnchorEvent` metadata to all 17 catalog rules without altering source durations.
  - Created standalone domain helpers for local calendar addition (`addCalendarDays`), rule lookup, window calculation, `BatchGuidance`, and `resolveEffectiveDate()` (ensuring printed packaging dates always take priority over calculated guidance dates).
  - Bumped database `schemaVersion` from 6 to 7, adding nullable guidance columns on `batches` and `guidance_change` on `batch_edits`, while keeping `batches.date_source` CHECK compatibility (`'printed'`, `'unknown'`).
  - Built `showApplyGuidanceSheet` (requiring explicit starting event + starting date before enabling Save) and `BatchGuidanceCard`, wired them through `GuidanceScreen` and `BatchDetailsScreen`, updated `EditBatchDialog` to clear incompatible guidance on storage changes, and wired effective suggested dates into status chips, sorting/filtering, and reminders (truthfully labeled `Suggested date (guidance)`).
- **Cause of errors / adjustments during implementation:**
  - `generate_image` outputs `.jpg` into the artifact directory and lacks shell access; sampled its corner background pixel (`#226345`) and converted/resized all 15 Android/web PNG targets + `colors.xml` via PowerShell `System.Drawing`.
  - Updated legacy v1–v5 migration fixtures in `test/stock_actions_test.dart`, `test/reminder_test.dart`, `test/batch_edit_test.dart`, and `test/food_photo_test.dart` to drop the new v7 guidance columns before running `onUpgrade`.
  - Fixed two test expectation/viewport issues in `test/calculated_guidance_test.dart`: `queryInventory()` defaults to `InventorySort.newest` (`[2, 1]` instead of `[1, 2]`), and the widget test needed `pumpAndSettle()` after `ensureVisible` plus an expanded test surface so the guidance card action button sat inside the clickable viewport.
- **Verification:** `flutter analyze` passed (`No issues found!`) and `flutter test -j 1` passed (`83/83` tests passing), alongside verified dimensions (`48`–`512` px) across all 15 generated Android/web PNG icons and valid XML resources.

## 2026-11-21 (14:56 +08:00)

- **Reason for change:** User confirmed Priority 1 (Android debug build, physical-phone startup, and physical-phone core/photo/notification acceptance) is complete and requested executing Priority 2 preparation tasks.
- **Documentation & Evaluation (`plans/Requirement Traceability and Evaluation.md`, `plans/Remaining Work and Recommendations.md`, `plans/Core Feature Checklist.md`):**
  - Created `plans/Requirement Traceability and Evaluation.md` with the full R1–R46 requirement traceability matrix (including M12 printed-time requirements R45–R46), build-specific defect log, physical-device timing sheet template, user evaluation summary template, and Android release-signing instructions.
  - Updated `plans/Remaining Work and Recommendations.md` to mark Priority 1 complete and reflect schema v6, 76 passing automated tests, and the new traceability/signing progress.
  - Updated `plans/Core Feature Checklist.md` with Milestone 12 (R45–R46) and verified test results.
- **Android release signing setup (`android/app/build.gradle.kts`, `.gitignore`):**
  - Wired `android/app/build.gradle.kts` to load `android/key.properties` for release signing when present, with safe fallback to debug signing when absent.
  - Added `/android/key.properties`, `*.jks`, and `*.keystore` to `.gitignore` to keep signing secrets out of source control.

## 2026-11-21 (14:45 +08:00)

- **Reason for change:** User requested optional expiry time-of-day (hours and minutes) input alongside printed dates so foods with only hours remaining can show an accurate hours-left countdown and trigger expiry-day reminders at the exact printed time.
- **Domain & logic (`lib/domain/batch.dart`, `lib/domain/date_status.dart`, `lib/domain/reminder.dart`, `lib/domain/inventory_query.dart`):**
  - Added optional `printedTime` (`HH:mm`) to `BatchDraft` and `BatchDetailsDraft`, validated to require `printedDate` and valid `00:00`–`23:59` time values, plus `BatchDraft.timeOnly()` and `dateTimeLabel`.
  - Added `DateStatus.hoursLeft` for same-day timed batches whose printed time is still in the future (transitioning to `DateStatus.past` once elapsed) and `hoursLeftLabel()` (`Xh Ym left`, `Xh left`, `Ym left`).
  - Updated `planReminders()` so expiry-day alerts (`lead == 0`) fire at `printedTime` when present, while lead-day alerts continue using `ReminderSettings` hour/minute.
  - Updated `queryInventory()` to evaluate `dateStatus()` with `printedTime` and break same-date ties by `printedTime` in `soonestDate` sort.
- **Database (`lib/data/inventory_database.dart`):** Bumped `schemaVersion` from 5 to 6, added nullable `printed_time TEXT` to `batches` in `onCreate` and `onUpgrade` (`from < 6`), and wired `printedTime` through `_insertBatch`, `loadBatches`, and `editBatchDetails`.
- **UI (`lib/add_groceries_dialog.dart`, `lib/edit_batch_dialog.dart`, `lib/widgets/batch_date_label.dart`, `lib/widgets/local_day_scope.dart`, `lib/inventory_screen.dart`, `lib/batch_details_screen.dart`):**
  - Added date-gated optional `showTimePicker` and **Clear time** actions to grocery entry and batch editing; clearing the date also clears the time.
  - Updated `BatchDateLabel` to display `YYYY-MM-DD HH:mm` and the live `Xh Ym left` countdown chip, and updated `LocalDayScope._refresh()` to also notify on hour/minute changes so countdowns stay current.
- **Cause of errors fixed during implementation:**
  1. `onCreate` initially omitted `printed_time TEXT` from `CREATE TABLE batches`; added it so new databases match schema v6.
  2. `LocalDayScope._refresh()` previously only called `setState` when calendar day changed, preventing same-day hour/minute countdown updates; expanded the check to include `hour` and `minute`.
  3. Legacy v1–v4 migration tests (`test/stock_actions_test.dart`, `test/reminder_test.dart`, `test/batch_edit_test.dart`, `test/food_photo_test.dart`) failed with `duplicate column name: printed_time` because they construct legacy DBs from `onCreate` and downgrade `user_version` without dropping `printed_time`. Updated all four legacy fixtures to `ALTER TABLE batches DROP COLUMN printed_time` before running the upgrade.
- **Tests:** Added unit, widget, reminder, and v5→v6 migration tests in `test/batch_test.dart`, `test/date_status_test.dart`, and `test/reminder_test.dart`.

## 2026-11-01

- Reviewed current Android Gradle/manifest configuration and recorded that the project is ready to attempt a debug build, while APK success and physical-device readiness remain unverified. No new Android build was run; the earlier disk-exhaustion failure remains the last native build result.
- Added `plans/Remaining Work and Recommendations.md` with prioritized build/device/notification acceptance checklists, final evaluation/submission tasks, conditional guidance-date and separate recognition work, optional camera capture, and recommendations for Git, local backups, realistic photo-volume checks and source review. Distinguished implemented features awaiting verification from unimplemented or optional scope.
- Linked the remaining-work document from README and corrected its stale schema-v4 summary to schema v5 with local photos and image_picker version. Documentation-only edits; no Dart reload or test rerun required. Checked the new document and README references locally.


- Added optional display photos per grocery batch. Added immutable bounded image bytes (`lib/domain/food_photo.dart`) and shared chooser/preview controls (`lib/widgets/food_photo.dart`) with image readability validation, cancellation/error handling, remove/change actions and explanatory tooltips. Installed pinned Flutter `image_picker` 1.2.4 and its resolved platform dependencies in pubspec/lockfile; Android already meets its min SDK 24 requirement. No recognition, OCR or automatic date/name entry.
- Integrated draft photos into independent multi-entry rows and explicit-save batch editing. Inventory cards show thumbnails and batch details show a larger image, with an unreadable-image fallback. Photo drafts are discarded by Cancel. Limited each photo to 5 MB and stored bytes locally rather than picker paths; no remote upload or old-image undo archive.
- Migrated database v4 to v5 with `batch_photos` and a lightweight photo-change description in append-only details history. Existing rows, preferences, dates and stock/event history remain. Photo and metadata writes are transactional, stale photo replacement/removal is rejected, and metadata-only edits preserve concurrently saved photos. Single-batch insert is now transactional with its photo. Updated legacy migration fixtures to reconstruct their older schemas.
- Added six photo tests for immutable/size-bounded bytes, preserved stock/date/waste with stale-photo rejection, v4 upgrade/reopen and independent batch images, rollback on failed photo/audit writes, chooser cancel/errors, and editor explicit save/cancel. Full suite passed 66 tests before the final rollback test was added; the final targeted photo and multi-entry runs passed all 14 tests. Corrected analyzer brace/import findings. Browser verification and final analysis results follow below.
- Browser acceptance exposed a Flutter web typed-array boundary error with unmodifiable byte views. Changed `FoodPhoto` to keep private owned bytes and export ordinary copies, preserving draft immutability while supporting web image decoding and SQLite bindings. Updated the immutability test and reran all six photo checks successfully. Added debug-only picker error diagnostics. Replaced the tiny image test fixture with a generated PNG containing valid checksums.
- Final verification: Flutter analysis passed with no issues. Isolated Chrome passed actual file-picker selection, entry preview, inventory thumbnail, detail image, SQLite persistence through full browser refresh, cancelled removal preserving the photo, and committed removal clearing it. Reviewed phone entry/inventory captures; scripts and fixtures remain in ignored `.dart_tool/` using the separate browser smoke profile. No personal user records were changed by these tests.
- Suppressed previous-name suggestions for empty entry fields after verification exposed an overlay covering Cancel; name searching still works. Targeted multi-entry checks passed without the offscreen warning.
- Dart MCP discovery/reload tools are unavailable. Used CLI hot restart for changed state/schema, then a complete preview restart to register the newly added photo-picker plugin. Updated README and the core checklist. Android physical picker/process-recovery checks remain pending with the existing native build/device limits.


- Implemented the user-approved UI/UX refresh. Added `lib/app_shell.dart` with labeled mobile bottom navigation, wide-screen rail, More tools and inventory refresh on tab return; connected it in `main.dart` and applied consistent green/off-white/white-card styling and control sizes.
- Reworked inventory into a compact, in-stock/soonest-date daily view with persistent Add groceries, All/Used up chips, clearer quantity/storage/date cards and direct Use/Discard actions. Preserved search/filter controls and added card-based details access. Defaults now favor active food; Show all still exposes used-up history.
- Added `lib/stock_action_dialog.dart` as a shared validated phone-sheet/wide-dialog form. `recordAction` now returns its committed event ID so quick-action snackbar Undo reverses the exact entry; stock, validation and waste semantics remain unchanged. Added reusable singular quantity formatting, including signed history quantities.
- Converted grocery entry to a full-screen `AddGroceriesScreen` in the existing entry source file. Added compact quantity/unit layouts, expandable storage/date summaries, automatic row focus/scroll and a keyboard-aware persistent Save area. Kept independent drafts, previous-name suggestions, atomic saving, cancellation and in-flight protection. Enabled multi-line validation messages.
- Simplified batch details with prominent daily actions, secondary correction/guidance, and collapsed stock/detail histories. Dashboard counts now use a responsive 2×2 phone layout. Guidance retains visible applicability/attribution and expands source details. Reminder help is expandable and lead-window labels are shorter; web-preview/platform honesty remains visible.
- Updated existing UI tests for new navigation, labels and expandable sections; corrected offscreen interaction/scroll settling in the tests. Added `test/ui_redesign_test.dart` with five meaningful checks: early food visibility/labeled tools, exact-event quick Undo preserving older waste, Save above a simulated keyboard with independent entries, tab-return refresh, and large-text/wide-screen layouts.
- Validation: all 61 tests passed in the full serialized suite; Flutter analysis passed. Subsequent targeted inventory checks passed without the earlier offscreen-tap warning. Visually reviewed phone inventory/entry/action/details/dashboard/More and desktop inventory. Isolated Chrome acceptance passed quick Use/Undo, two-entry save/search, reports and More tools; the harness uses full accessible ListTile labels for More destinations.
- Updated README, `plans/UI UX Review.md` and the numbered core checklist with the implemented design and checks. Browser fixtures/capture scripts/images remain under ignored `.dart_tool/`; no user browser records were changed by these isolated checks.
- Used CLI hot restarts for new state/navigation and hot reloads for presentation edits; Dart MCP discovery/reload tools are unavailable. Some inactive-client web reassembly calls timed out; full browser reloads loaded the verified redesign. No schema, package or Android configuration changes; prior Android APK/device verification limits remain.

- Reviewed UI/UX at phone dimensions (390 × 844), capturing inventory, entry and batch details in the isolated browser profile and reading report/reminder layouts. Added `plans/UI UX Review.md` with concrete findings, a proposed design direction and implementation order. No application source or data changed; no Flutter reload or test rerun was needed. Proposed design changes are not yet implemented.

- Added inventory browsing polish: name search, expandable storage/date/stock filters, matching/total counts, newest/date/name sorting, clear/reset controls and a no-match recovery state. Kept all batches visible by default. Active/depleted filtering preserves records and history.
- Added pure Dart inventory-query logic with case-insensitive word matching and stable sort tie-breaking; past dates sort first and unknown dates last for soonest-date order. Subscribed inventory membership to the existing local-day scope so date filters update at midnight/resume. Criteria stay applied on return from batch management and reset on page/app restart.
- Added six tests for combined criteria, nonmutating/stable sorting, date-boundary membership, narrow-screen search/filter/reset, retained active-only criteria after depletion and midnight refresh. Corrected the new test's scroll target to distinguish inventory scrolling from text/dropdown scrollables. Fixed one lint finding; final Flutter analysis passed.
- Updated README and numbered feature checklist. No data/schema/dependency changes. Used CLI hot restart for new view state and hot reload for the simple-method/style update because Dart MCP discovery/reload tools are unavailable.
- Final verification: all 56 tests passed in the serialized full suite; Flutter analysis passed. Isolated Chrome verified inventory search, no-match recovery/reset and soonest-date sorting controls. Temporary browser automation stays under ignored `.dart_tool/`; saved inventory was not changed by browsing.

- Implemented saved-batch detail editing via a pencil-icon action in Manage batch. Added validated food name/storage/printed-date fields, date clearing, save/cancel/error states and duplicate-save/back-navigation protection. Quantity and unit stay fixed; remaining stock still uses stock actions.
- Added validated detail drafts and timestamped before/after audit records. Schema v4 adds indexed, append-only `batch_edits`; updates and audit inserts commit atomically. Reject stale forms and skip no-op audit entries. Preserve all stock events, waste totals and reminder preferences.
- Batch details now show separate Details history. Saving refreshes date labels/inventory, emits the post-commit change signal and resynchronizes reminders; clearing dates cancels planned alerts. Reports and name reuse read corrected names.
- Added six tests; all 50 tests passed in the serialized full suite and Flutter analysis passed. Tests cover audit immutability, stale/no-op handling, atomic rollback, v3 migration/reopen, reminder replacement/cancellation and UI validation/cancel/save. Updated legacy v1/v2 migration fixtures for the new table.
- Updated README and numbered feature checklist. Invoked CLI hot restart after new state/data initialization; Dart MCP discovery/reload tools are unavailable. No dependencies or Android build configuration changed; prior native-build/device limitations remain.
- Isolated Chrome check passed: created a dated batch, edited its name, cleared its printed date, verified Details history and retained the change after refresh. Updated the temporary harness to wait for loaded inventory/enabled controls after its first attempt clicked during loading; no app-code fix was needed.

- Implemented reminder settings and upcoming-alert preview with enable/disable, daily local time, one-/three-day lead window, explicit save/resync and Android test-notification control. Added bell-icon access and truthful web-preview labeling.
- Added pure Dart planning with stable batch/day IDs, calendar-based scheduling and exclusions for unknown/past/depleted batches and elapsed times. Added a serialized reminder controller, post-commit inventory-change stream and startup/resume lifecycle integration; depletion/undo/correction synchronize the plan without changing stock/waste semantics.
- Upgraded schema v2 to v3 with persisted reminder settings and retained inventory/history. Updated the legacy v1 test fixture. Added seven tests for planning, exclusions, boundaries, persistence/migration, cancellation/restoration/disable, failed-platform retry and web preference behavior.
- Pinned flutter_local_notifications 22.3.3, timezone 0.11.2 and flutter_timezone 5.1.1; updated pubspec/lockfile and generated plugin metadata. Added native Android notification drawable, permissions, boot/scheduled receivers and Gradle desugaring; minimum Android API is 24 and compile SDK is at least 36. No exact-alarm permission is requested.
- Reminder-specific tests passed; final Flutter analysis passed after style fixes. The first full suite had a preview-visibility test failure, corrected by using an appropriate test viewport. A later full run was interrupted when the disk filled during the Android debug build.
- Android debug build failed due to insufficient disk space while resolving/transforming native dependencies, so no verified APK or device-delivery claim is made. Stopped this attempt's identified test/Gradle processes; verified resolved paths and removed only generated `build/app` plus the exact failed test temp directory `flutter_tools.5e07d246`, recovering about 2 GB. Preserved source, browser data and global caches.
- Restarted the CLI web server on the same address after recovery, with full tests running one file at a time to reduce disk use. Dart MCP discovery/reload tools remain unavailable; used CLI hot restart/reload, then a clean restart after a web reassembly timeout during resource exhaustion.
- Added `plans/Reminder Behavior.md`; updated README and numbered core checklist with platform limits, native validation steps and remaining completion work. Temporary browser harness changes remain under ignored `.dart_tool/`.
- Final serialized regression run completed: all 44 tests passed; Flutter analysis passed. The clean web rebuild completed after 116 seconds; the initial browser retry arrived before the rebuild was ready, so browser validation was rerun after server readiness.
- Final isolated Chrome check passed: enabled reminder settings persisted through page reload and the screen clearly identified preview-only web behavior. Visually inspected the rendered reminder settings/status. Adjusted the temporary automation to assert the persistent preview notice after its dynamic-status accessibility assertion did not expose visible text; no app code change was needed.

- Implemented milestone 6: bundled 16-food/17-condition storage-reference catalog, pure Dart search/filter matching, offline guidance screen, source page/section/review-date display, selectable URLs and copy-citation action. Added inventory book-icon access and batch-context food/storage search.
- Verified durations against the Wyoming Department of Health's published FoodKeeper chart and National Mango Board's whole-ripe-mango page. Recorded source provenance, page locations, catalog version and review date in `plans/Guidance Sources.md`. Official FSIS JSON returned HTTP 403, so the historical 2018 chart is labeled explicitly; no third-party duration guesses were substituted.
- Kept references separate from batch dates: no automatic rule assignment or calculated date while the starting event/date is unrecorded. Unsupported food/storage combinations show no estimate. No stock, waste, schema or dependency changes.
- Added five guidance tests; all 37 tests passed after fixing a real narrow-screen app-bar overflow caused by the extra action icon. Made the inventory title flexible. Final Flutter analysis passed after two style fixes.
- Invoked CLI hot restart for new guidance state initialization and hot reload for UI/style updates because Dart MCP discovery/reload tools are unavailable. Updated README and numbered feature checklist; reminders are next, and calculated suggestions require a separate persisted-anchor change.
- Isolated Chrome guidance check passed: catalog navigation, mango search/source display, pantry mismatch with no estimate, fridge match, and explicit reference-only/no-calculated-date labeling. Temporary browser harness remains under ignored `.dart_tool/`.

- Implemented milestone 5: extracted grocery entry into `lib/add_groceries_dialog.dart`, replacing the old single-row dialog in inventory. Added independent keyed rows, add/remove controls, per-row date/unit/storage/quantity fields, validation, help tooltips and save-all/cancel behavior. Removed the obsolete dialog and its private helpers from `inventory_screen.dart`.
- Added case-insensitive search/reuse of previously saved food names, with newest spelling first and up to eight displayed suggestions. Suggestions include depleted batches but copy only the name; new dates and quantities stay independent. Manual input remains available if name loading fails.
- Added `addBatches` with a reviewed-row snapshot and transactional all-or-nothing inserts. Failed saves retain drafts and save no new rows. Controls and duplicate submissions are disabled while saving. No database schema or dependency changes.
- Added eight milestone tests; all 32 tests passed. Coverage includes actual SQL rollback on a later insert, independent same-food dates, previous-name deduplication/depletion, invalid-row removal, multi-row save/cancel, suggestion selection, failed-save retry and duplicate-submit protection. Fixed three style findings; final Flutter analysis passed.
- Isolated Chrome verified two-row entry, independent saved batches and persistence after refresh. Invoked CLI hot restart for new entry state initialization and hot reload for simple-method changes; no Dart MCP discovery/reload tools are available in this session.
- Updated README and numbered feature checklist. Temporary browser-check scripts/screenshots remain under ignored `.dart_tool/`. Source-cited guidance is the next milestone; image processing remains separate.

- Implemented milestone 4: dashboard and waste-log routes accessible from inventory app-bar icons with tooltips. Dashboard shows total/active/depleted batch counts, unreversed disposal count and remaining/disposed quantities by pieces/g/mL. Waste log shows unreversed disposals newest first, reasons, local timestamps, batch/event IDs and links to history.
- Added pure Dart report models and a transactional database snapshot for inventory/disposal reads. Reports exclude consumption, corrections and reversed disposals. Returning from batch history or the waste log reloads the parent report; added refresh, empty and retry states. No schema/dependency changes.
- Added reporting tests for known totals, empty data, compatible units, narrow-screen navigation/undo refresh and read-error recovery. Initial narrow-screen test needed scroll-until-visible for lazily built content; adjusted the test harness.
- Flutter analysis passed. Isolated Chrome verified dashboard, disposal log, undo refresh and persistence after reload. Invoked CLI hot restart after Dart state/data changes because no Dart MCP connection/reload tools are available.
- Updated README and numbered core-feature checklist; multi-row entry/name reuse is the next milestone. Temporary browser harness changes stay under ignored `.dart_tool/`.
- Final milestone 4 verification: all 24 tests passed in the full regression run; Flutter analysis and isolated-browser reporting checks passed.

- Implemented milestone 3: pure Dart calendar-day classification and shared date labels on inventory and batch details. Added text/icon/color indicators for more than 3 days away, 1–3 days, today, past and unknown, with printed-date provenance and explanatory tooltips.
- Added a shared lifecycle-aware local calendar clock around the app: midnight refresh, app-resume refresh, a minute-level check for foreground clock/date changes, and timer/observer cleanup. Calendar arithmetic uses UTC-normalized date components to avoid DST elapsed-hour errors; displayed status follows device-local dates.
- Added six date tests; all 19 tests passed and Flutter analysis reported no issues. Tests verify that past dates do not mutate stock, waste or event history. No schema/dependency changes.
- Updated README and numbered feature checklist. Discovered no Dart MCP reload tools; invoked CLI hot restart for the new date-clock state initialization. Temporary browser-check harness remains under ignored `.dart_tool/`.
- Browser date check: selected today's printed date with the real date picker and verified Today on inventory and details in isolated Chrome. Expanded the automation viewport after its first attempt could not reach the date picker; no app data was altered outside the isolated profile.

- Implemented milestone 2: Manage batch screen, consume/dispose/correct dialogs, optional reasons, stock/waste summaries and timestamped batch history with action tooltips. Inventory now displays derived remaining stock and marks depleted batches while retaining history.
- Added pure Dart stock validation and signed events, transactional stock checks, stale-form rejection and derived depletion/reactivation. Stock corrections set the actual quantity and never count as waste.
- Added linked undo entries to correct mistakes without deleting history; reversed disposals are excluded from waste. Undo cannot be repeated or produce invalid stock. SQL triggers prohibit event updates/deletes.
- Upgraded SQL schema from v1 to v2 with an atomic migration adding events, index and append-only triggers; existing inventory is retained. No dependency changes.
- Added eight milestone tests (13 total passing), including v1 migration/reopen, waste separation, validation, undo, competing withdrawal/stale form handling and UI save/cancel/return flow. Fixed lint findings; final Flutter analysis passed. Formatted existing tests as part of the Dart formatter run.
- Updated README and numbered feature checklist for stock actions and schema v2. Used CLI hot restart after Dart data/state changes because Dart MCP tools are unavailable; kept the same browser address/storage.
- Browser verification passed in isolated Chrome: preserved earlier inventory through the v2 upgrade, added a batch, consumed it to depletion, corrected it to reactivate, disposed a quantity, undid disposal, and retained the batch after refresh. The test browser first needed a full page refresh to load the restarted web build; no application defect was found.

- User confirmed browser refresh persistence. Added hover/tap help tooltips for food name, quantity, units, storage, printed-date entry and inventory date labels in `lib/inventory_screen.dart`. Kept visible field labels and helper text. No storage/schema changes.
- Tooltip validation: formatted the Dart file and ran Flutter analysis with no issues. Dart MCP tools remain unavailable; attempted VM-service hot reload, which returned a client JSON-format error. Restarted the identified local Flutter web server on the same host/port as the fallback.

- Scaffolded the Flutter web/Android project (platform configuration, initial assets, lint setup, dependency manifest/lockfile and IDE metadata). Installed Flutter 3.47.2 / Dart 3.13.2 with Drift 2.35.3 and drift_flutter 0.3.1; pinned the database dependencies.
- Implemented manual single-batch entry, validated integer quantities/units/storage/calendar dates, optional printed dates, inventory loading, save/cancel states and recoverable errors in `lib/`. Added SQL schema v1 and native/browser local persistence. Each entry remains a separate batch.
- Added matching official Drift WASM/worker browser assets and updated app metadata. Kept generated Flutter launcher icons for this initial functional build.
- Added five passing tests covering domain validation, SQL persistence across reopen, and entry/cancel interaction. `flutter analyze` completed with no issues. Android execution remains unverified.
- Launched the local web server at `http://127.0.0.1:5173`. Isolated headless Chrome rendered inventory and retained a saved batch after refresh. An initial automation assertion failed because accessibility was not re-enabled after navigation; inspecting the refreshed screen confirmed the record remained.
- Added README run/test instructions, a PowerShell web-launch helper, and a numbered core-feature checklist. No Dart MCP running-app/reload tools were available; the app was launched through Flutter CLI after code creation. The standard Flutter batch launcher stalled, so the SDK tool snapshot was invoked directly with approved SDK-cache access. Later Dart edits only added lint-required braces and did not change behavior.
- Local build output, test browser profile, screenshot and temporary browser-check script live under ignored `.dart_tool/`; no recognition implementation was added.
- Corrected the browser-check harness to wait for Flutter readiness and re-enable accessibility after refresh. The complete browser add-and-refresh persistence check then passed. Test groceries exist only in the isolated smoke-test profile.

- Recorded the user's decision to develop the core app first and handle image processing as a separate workstream. Removed the camera experiment from week four; current completion criteria exclude recognition. No application code changed.

- Updated the development plan with the user's one-month deadline, web-first testing preference, sequential feature gates and clarified grocery-camera intent. Preserved the unresolved single-item versus batch-capture choice.
- Documented browser/native persistence separation, Android validation needs, recognition limits and a bounded camera experiment. This update supersedes the earlier ten-week estimate in the feasibility review. The DOCX plan remains unsynchronized.
- Confirmed Flutter and Dart commands are available on PATH. No Dart source was edited.

- Reviewed `plans/FreshKeep Development Plan.md` and inspected the workspace for Flutter source/configuration.
- Added `plans/Feasibility Review.md` with an MVP feasibility decision, schema ambiguities to resolve, reminder requirements, delivery assumptions and execution order.
- Left the development plan and its DOCX copy unchanged. No application code was changed; Flutter hot reload/restart does not apply.
- Created this file as the persistent offline change log requested in the project instructions.
