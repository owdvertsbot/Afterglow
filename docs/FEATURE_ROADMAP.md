# Afterglow — Milestone-by-Milestone MVP & Product Roadmap

> **Document Status:** Final Pre-Implementation Delivery Plan (v1.2 — `2026-11-29`)  
> **Execution Strategy:** Small, vertical, independently testable milestones realistic for a **solo developer**—shipping zero incomplete placeholder screens.

---

## 1. MVP Milestone Dependency Graph (`Milestones 1 → 7`)

```mermaid
flowchart LR
    M1["M1: Scaffold & Ultraviolet Cinema Design System"] --> M2["M2: Local SQLite & Library / Watchlist / Ratings"]
    M2 --> M3["M3: TMDB Edge Gateway, Search & Discovery"]
    M3 --> M4["M4: Movie Detail, Watch History & Profile"]
    M4 --> M5["M5: TV Detail, Episode Tracking & Spoiler Veil"]
    M5 --> M6["M6: Optional Account Auth, Linking & Cloud Sync"]
    M6 --> M7["M7: Android Polish, Profiling & Release Readiness"]
```

Why **Local-First Tracking (`M2–M5`) precedes Optional Cloud Auth & Sync (`M6`)**:
1. It guarantees Afterglow works genuinely and completely **without an account** from its foundation rather than retrofitting local mode onto a cloud-dependent app.
2. Every screen introduced in `M2` through `M5` is immediately real, persistent, and testable—never a stubbed UI shell waiting several milestones for wiring.

---

## 2. Detailed Solo-Developer MVP Milestones (Stage 1 — Android v1.0)

### Milestone 1 — Project Scaffold, Foundational Design System & Design Showcase
- **Dependencies:** Explicit Product Owner approval to begin implementation.
- **Scope:**
  - Create Flutter `>=3.50.0` project configured with verified stable dependencies, strict `analysis_options.yaml` layer-import rules, and bundled OFL fonts (*Plus Jakarta Sans*, *JetBrains Mono*).
  - Implement provisionally approved *Ultraviolet Cinema* 90/10 semantic tokens for *Night Premiere* (`#0A0A0E` Dark) and *Daylight Iris* (`#F6F6FA` Light), custom `AfterglowEclipseMark`, `AfterglowImage` (`ResizeImage` + `1px` rim, no premature `ThumbHash` pipeline), portrait `2:3` `PosterCard` & collection cards, `16:9` `LandscapeMediaCard`, core pill/avatar controls, and `AdaptiveScaffold` (`Home`, `Search`, `Watchlist`, `Library` + top-right `Profile` avatar).
  - Self-contained **Design System & Product Showcase** demonstrating unobstructed integrated `16:9` hero spotlight, portrait `2:3` movie/series collection cards, long multi-line titles, and populated/empty/shimmer states (`HalfStarScrubber` and `SpoilerGuard` deferred to their respective feature milestones).
- **Acceptance Criteria:**
  - `flutter analyze --fatal-infos --fatal-warnings` passes with `0` issues.
  - Dark and Light themes meet WCAG 2.2 AAA/AA+ contrast targets and handle `200%` text scaling (`TextScaler.linear(2.0)`) without overflow.
  - `flutter build apk --debug` succeeds cleanly against Android SDK 35/36.
- **Required Tests:** Token contrast unit tests, foundational component accessibility (`48×48dp` + `Semantics`) & `200%` text-scale tests, and dual-theme Golden snapshot tests for the Design System Showcase.

---

### Milestone 2 — Local-First SQLite Core, Library, Watchlist, Favourites & Half-Star Ratings
- **Dependencies:** M1.
- **Scope:**
  - Implement pure Dart domain models (`MediaWork`, `HalfStarRating`, `FlexibleWatchDate` with `'exact_day'`, `'year_month'`, `'year_only'`, `'unknown_past'` and non-future calendar validation, `UserMediaEntry`, `WatchLog`) and `Drift` SQLite database (`schemaVersion = 3`, `account_user_id IS NULL` for local-only data with partial unique indexes).
  - Implement **`HalfStarScrubber`** (`0.5–5.0★` with live drag preview + serialised coalesced commit), **Personal Library** (independent Collection vs. chronological Viewing Logs, lazy sliver grid/list toggle, `Movies`/`Series`/`Anime` & status filters, sorting), **Watchlist** (runtime/year/title sorting, `Movies`/`Series`/`Anime` filters, swipe-left remove with `5s Undo`), **Favourites**, long-press quick-action sheet, and **`WatchLogSheet`** (multiple watch logs/rewatches, non-fabricated historical dates, auto-status reconciliation on log deletion, and `0.5–5.0★` ratings).
  - *Pre-M5 TV Series Boundary:* Until Milestone 5 introduces season/episode tracking, logging a viewing on a TV series transitions untracked/watchlisted series to **`Watching`** (never auto-implying full-series completion or displaying fabricated episode progress bars).
- **Acceptance Criteria:**
  - Users can manage library statuses, favourites, half-star ratings, and multiple historical watch logs locally across cold app restarts in `< 100ms` with zero network connection, removing items from Collection without erasing Viewing History.
  - SQLite `CHECK` constraints and domain validation reject invalid rating bounds, future dates, and mismatched partial dates.
- **Required Tests:** Domain unit tests (half-star math, flexible-date sorting & future-date bounds, rewatch derivation), `Drift` repository & `v1→v2→v3` migration tests, and `HalfStarScrubber`/Library/Watchlist/`WatchLogSheet` widget, accessibility & Golden tests.

---

### Milestone 3 — Supabase Catalogue Edge Gateway (`TMDB`), Discovery & Unified Search
- **Dependencies:** M1, M2.
- **Scope:**
  - Create initial Supabase catalogue migrations (`media_works`, `external_media_refs`, `media_seasons`, `media_episodes`, `provider_snapshots` + read-only RLS) and the `catalogue-gateway` Deno Edge Function (`TmdbProviderAdapter` behind `CatalogueProvider` port, IP/JWT rate limiting, TMDB secret isolation).
  - Build **Home / Discovery** (*Featured Spotlight*, curated Movie/TV/Genre rails) and **Unified Search** (`0ms` instant local-library matches + `220ms` debounced TMDB search) connected directly to the M2 local Library/Watchlist actions.
- **Acceptance Criteria:**
  - Searching or browsing real Movies & TV Series caches canonical `media_works` locally and allows immediate Watchlist/Library/Rating actions without an account.
  - `TMDB_API_READ_TOKEN` does not exist anywhere in client source, assets, or APK binary; TMDB attribution is displayed cleanly.
- **Required Tests:** Deno Edge Function contract tests (recorded TMDB fixtures, `external_ids` mapping, rate-limit/timeout handling), `pgTAP` catalogue RLS tests, and Search/Discovery widget tests (including offline fallback to local library search).

---

### Milestone 4 — Movie Detail, Watch History Diary & Personal Profile / Settings
- **Dependencies:** M2, M3.
- **Scope:**
  - Build complete **Movie Detail** screen (unobstructed `16:9` backdrop + `2:3` poster header, shared-element `Hero` transition, `prefer_original_titles` subtitle logic, synopsis, *Your History* rewatch/rating summary card, `4:5` cast/director credits, TMDB attribution).
  - Build chronological **Watch History** diary (honest grouping of exact dates, month/year, year-only, and unknown-past logs; rewatch badges; log editing/deletion) and **Profile & Settings** (opened from the top-right avatar: tabular personal counts, Theme & Original-Title toggles, Spoiler default toggle, *"Stored on this device only"* indicator, and **Local JSON Backup Export**).
- **Acceptance Criteria:**
  - Complete end-to-end local movie discovery → detail → rating/rewatch logging → Watch History → JSON export loop works seamlessly online and offline.
- **Required Tests:** Original-title resolver unit tests, Movie Detail & Watch History Golden/widget/accessibility tests, and JSON backup serialisation tests.

---

### Milestone 5 — TV Series Detail, Episode-Level Tracking & Unwatched Spoiler Protection
- **Dependencies:** M3, M4.
- **Scope:**
  - Implement **`SpoilerGuard`** and build **TV Series Detail** screen, season selector tabs, structured `EpisodeTrackRow` list (one-tap & swipe-right check-off, *"Mark previous unwatched episodes watched"* smart prompt, `Season 0` specials handling), default `SpoilerGuard` veiling unwatched episode stills/synopses, and activate the live **Continue Watching / Up Next** shelf at the top of Home.
- **Acceptance Criteria:**
  - Checking off an episode updates season progress immediately, advances *Continue Watching* to `E+1` (ignoring unaired future episodes), and automatically unveils that episode's synopsis/still while keeping subsequent unwatched episodes veiled from both visual view and screen readers.
- **Required Tests:** `SeriesProgressCalculator` & `SpoilerVisibilityPolicy` unit tests (aired vs. unaired, `Season 0`, out-of-order episode checks, unchecking episodes), plus `SpoilerGuard`, TV Detail & *Continue Watching* widget/accessibility tests.

---

### Milestone 6 — Optional Supabase Auth, Account Linking & Bidirectional Cloud Sync
- **Dependencies:** M2–M5.
- **Scope:**
  - Add Supabase cloud user migrations (`profiles`, `user_preferences`, `user_media_entries`, `watch_logs`, `episode_watch_states`, `processed_sync_ops`, `sync_push_batch` RPC, permanent-account owner RLS `(SELECT auth.uid()) = user_id`) and `account-delete` Edge Function.
  - Implement optional Auth flows (`Email OTP / Password / Google OAuth` with `flutter_secure_storage` `RSA OAEP` + `AES-GCM` async session storage), `AccountLinkMigrator` (`account_user_id IS NULL → New Account` atomic claim; `NULL → Existing Account` explicit Merge vs. Keep-Separate prompt), `SyncCoordinator` (`sync_outbox` idempotent push + `server_change_seq` tombstone delta pull), and safe Sign-Out unsynced-edits warning.
- **Acceptance Criteria:**
  - Local-only user creating a new account sees 100% of their library, ratings, watch logs, and episode progress backed up without loss.
  - Signing into an existing populated account prompts explicitly before merging and never silently discards local data.
  - Two simulated clients updating different fields (or deleting/unchecking items via tombstones) converge deterministically.
- **Required Tests:** Docker `pgTAP` RLS security suite (proving cross-user & `anon` isolation), multi-device conflict/tombstone/idempotency sync integration tests, and account-linking/sign-out safety tests.

---

### Milestone 7 — Android Release Hardening, Real-Device Profiling & Final QA
- **Dependencies:** M1–M6.
- **Scope:**
  - Verify Android 15/16 Predictive Back across all routes/sheets, edge-to-edge system bar contrast in both Dark & Light modes, adaptive + monochrome launcher icons, R8/ProGuard release minification rules, physical-device scroll/memory profiling on 300+ poster libraries, and full TalkBack + `200%` font-scale walkthrough.
- **Acceptance Criteria:**
  - Release `.aab` and `.apk` build cleanly, cold-start offline into cached Home/Library instantaneously, sustain smooth scrolling without decoded-bitmap memory spikes, and pass all automated CI gates.
- **Required Tests:** Full regression run (`dart format`, `flutter analyze`, `flutter test`, `deno test`, `supabase test db`, `flutter build apk --release`) + physical Android device sign-off checklist.

---

## 3. Post-MVP Roadmap Stages (Deferred Until After Android v1.0)

- **Stage 2 — Personal Expression & Curation (`v1.1 – v1.2`):**
  1. **Private Viewing Reflections** (personal written notes on titles and watch logs, deferred from MVP).
  2. **Personal Collections** (custom themed/ranked lists with fractional drag-and-drop ordering).
  3. **Activity Heatmap, Personal Statistics & Studio Shareable Cards**.
- **Stage 3 — Native Utility, Smarter Discovery & Cross-Platform Expansion (`v1.3 – v2.0`):**
  1. **Android Home-Screen Widgets** (native Kotlin Jetpack Glance *Continue Watching* widget).
  2. **Advanced Faceted Filtering & Smarter Personal Recommendations**.
  3. **Evaluated Secondary Metadata Providers** (AniList / TVDB added *only* if real usage demonstrates clear TMDB gaps).
  4. **iOS & Web (`Wasm` — following dedicated `OPFS`/`IndexedDB` & CORS storage validation) Releases**.
- **Stage 4 — Long-Term Ecosystem (`v2.1+`):**
  1. **Windows, macOS & Linux Desktop Clients** and **External CSV/XML Importers** (Letterboxd, IMDb, Trakt, MAL).
  2. **Optional Social/Community Possibilities** *(strictly unapproved; considered only upon explicit future product direction)*.
