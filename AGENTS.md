# AGENTS.md — Permanent Engineering, Product & UX Constitution for Afterglow

> **Mandatory Reading for Every Coding Session & Automated Agent**  
> Read this file completely before proposing changes, installing packages, modifying database schemas, or writing UI code in this repository.

---

## 1. Current Project Phase & Execution Gate

- **Current State:** **Milestone 2 + Milestone 2.1 Hardening Complete (`2026-11-29`).** Local-first SQLite tracking foundation (`Drift` `schemaVersion = 3`: `media_works`, `user_media_entries`, `watch_logs`, `user_preferences` with `account_user_id IS NULL` partial unique indexes, strict `CHECK` constraints, composite `(media_type, tmdb_id)` upsert reconciliation, and auto-status log provenance), `GoRouter` 4-tab shell (`Home`, `Search`, `Watchlist`, `Library`) + top-right `Profile` avatar, persistent **Watchlist** (runtime/recent/year/title sort, `Movies`/`Series`/`Anime` filters + swipe-left `5s Undo`), **Personal Library** (independent Collection lazy sliver grid/list + chronological Viewing Logs), **`0.5–5.0★` `HalfStarScrubber`** (`1..10` integer steps with live drag preview + coalesced commit), **Multiple Viewing Logs & Rewatches** across all 4 non-fabricated, non-future historical date precisions (`exact_day`, `year_month`, `year_only`, `unknown_past`), truthful pre-M5 TV `Watching` tracking, automated `v1→v2→v3` SQLite restart/migration/accessibility/`200%` text-scale/Retina Golden tests, and debug Android APK + Web compilation verified.
- **Strict Gate:** Do **NOT** implement **Milestone 3** features (live TMDB `catalogue-gateway` Edge Function, `supabase_flutter`, or remote cast/crew discovery), initialise Supabase, or create cloud resources until the Product Owner gives **explicit approval** to start **Milestone 3**.

---

## 2. Product Identity & Non-Negotiable Priority Order

Afterglow is a production-grade **personal cinema and television companion**. It is **NOT** a quick prototype, CRUD admin dashboard, static text reader, or premature social network.

Resolve all engineering and design trade-offs strictly in this order:
1. **Exceptional UI/UX** *(Primary product requirement and core engineering responsibility)*
2. **Excellent usability and interaction design**
3. **Reliable and intuitive movie / TV tracking**
4. **Performance and responsiveness**
5. **Cross-platform architecture** *(Android first; architected for iOS, Web, Windows, macOS, and Linux)*
6. **Scalability, maintainability (for a solo developer), and security**

---

## 3. Final Approved Technical, Design & MVP Baseline

1. **Verified Stable Stack (`2026-11-29`):**
   - `Flutter >=3.50.0` (`3.50.0` local `/opt/flutter`, `3.50.1` latest stable patch) / `Dart ^3.14.0` + `material_ui: ^1.11.1` *(Flutter 3.50 standalone Material UI package)*
   - `supabase_flutter: ^2.18.3` *(stable only — never use `3.0.0-dev` prereleases)*
   - `flutter_riverpod: ^3.5.0` *(stable; manual `Notifier` / `AsyncNotifier` providers; no codegen bloat or `experimental` imports)*
   - `drift: ^2.35.4` + `drift_flutter: ^0.3.1` *(dev: `drift_dev: ^2.35.3`, `build_runner: ^2.17.1`)*
   - `go_router: ^18.1.4` *(stable)*
   - `flutter_secure_storage: ^11.2.0` *(Android Keystore `RSA OAEP` + `AES-GCM` cipher storage)*
   - `cached_network_image: ^4.0.7` *(wrapped inside `AfterglowImage` with `ResizeImage` memory caps)*
2. **Approved Visual & Navigation Baseline:**
   - **Colour System (Provisionally Approved):** **Ultraviolet Cinema (*Night Premiere* `#0A0A0E` Dark & *Daylight Iris* `#F6F6FA` Light)** maintaining a strict **90/10 neutral-to-ultraviolet balance** (90% neutral obsidian/porcelain, `1px` hairline edges, and crisp `#F6F6FA`/`#111118` spotlight pills; 10% disciplined Royal Iris `#5E3BEE`/`#502EE6` ambient crown glow & brand accents).
   - **Hero & Artwork Ratios (Approved):** Integrated `16:9` cinematic spotlight stage (artwork kept unobstructed so text never covers faces or important subjects, dissolving cleanly into the stage footer), `16:9` clean episode stills for *Continue Watching*, and **portrait `2:3` posters** for movie and series collection cards.
   - **Primary Navigation (Approved):** Exactly four primary destinations — **`Home`** (primary home for Discovery), **`Search`**, **`Watchlist`**, and **`Library`** — with **`Profile`** accessible through the **top-right avatar** (never replacing `Watchlist` with `Explore`).
3. **Approved Local-First Auth & Sync Model:**
   - **Zero-account local-first onboarding (`account_user_id IS NULL` in SQLite — never literal `'local'` in a UUID field):** Users can use Afterglow immediately offline/online without creating an account. Do **not** use `supabase.auth.signInAnonymously()`.
   - **Optional cloud backup & multi-device sync:** Enabled when creating or signing into a permanent Supabase account (`account_user_id = auth.uid()`).
   - **Zero silent data loss:** Never silently discard local data during sign-in, sign-out (warn if `sync_outbox` has unsynced edits!), or account switching (prompt to *Merge* vs. *Keep Separate* when signing into an existing populated account).
4. **Approved MVP Scope:**
   - **Included:** Local-first onboarding, Home/Discovery + *Continue Watching*, Unified Search, Movie & TV Browsing/Details, Personal Library, Watchlist, Favourites, `0.5–5.0★` half-star ratings, Watch History with multiple watch logs (rewatches) and non-fabricated historical date precision (`exact_day`, `year_month`, `year_only`, `unknown_past`), Episode-Level Tracking, default unwatched episode spoiler protection (`SpoilerGuard`), original-title display preference, Personal Profile + Local JSON Export, and optional Supabase Account Sync.
   - **Deferred Post-MVP:** Private viewing reflections (Stage 2), Personal Collections (Stage 2), Activity Heatmap/Stats & Shareable Cards (Stage 2), Home-Screen Widgets (Stage 3), secondary metadata providers (conditional), and all social/community features (unapproved).

---

## 4. Mandatory Architectural, UX & Security Guardrails

- **No Overengineering or Premature Native Bridges:** No single-line pass-through `UseCase` classes, no unjustified third-party packages (including no premature `ThumbHash` image-processing pipeline in M1), and **no custom Kotlin `MethodChannel` bridges or display refresh-rate negotiation in MVP** before a concrete product requirement demands them.
- **No Rendering or Cross-Platform Myths:** Impeller does **not** guarantee 60/120fps—enforce `ResizeImage` (`memCacheWidth`), granular `.select(...)` rebuilds, and zero scrolling `BackdropFilter` stacks. Evaluate Web SQLite/Wasm (`sqlite3.wasm`, `OPFS`/`COOP`/`COEP` vs. `IndexedDB`) and Web image caching separately from native SQLite when Stage 3 begins.
- **No Placeholder / Incomplete Screens:** Deliver each milestone (`M1 → M7` in [`docs/FEATURE_ROADMAP.md`](docs/FEATURE_ROADMAP.md)) as a working, tested vertical slice.
- **Layer Isolation:** Zero `supabase_flutter`, `drift` SQL, or HTTP imports inside presentation widgets/controllers; zero cross-feature internal imports.
- **UI/UX & Accessibility Discipline:** Semantic tokens only; **zero click sound effects**; zero artificial waits or bouncy overshoot; `48×48dp` minimum touch targets; `200%` text-scale resilience; `SpoilerGuard` hiding veiled text from screen readers until tapped.
- **Security Discipline:** Enable and force permanent-account owner RLS (`TO authenticated USING ((SELECT auth.uid()) = user_id)`) on every cloud user table, verified directly by `pgTAP` (`is_anonymous` is an `auth.jwt()` claim, not a table column). Keep `SUPABASE_SERVICE_ROLE_KEY` and `TMDB_API_READ_TOKEN` strictly inside Supabase Edge Function secrets.

---

## 5. Frontend Engineering & UX Quality Mandate

Act as a **senior corporate frontend engineer, principal product designer, and interaction-design specialist** (10+ years building polished consumer products). Treat the frontend as a first-class product responsibility—never as a minimal UI wrapper around backend/database plumbing (full mandate: [`docs/FRONTEND_UX_MANDATE.md`](docs/FRONTEND_UX_MANDATE.md)):

1. **Understandable Without Explanation:** Make every screen effortlessly intuitive without childish simplification, icon-caption clutter, or tutorial walls. Prefer clear visual communication over prose; use purposeful illustrations only where they communicate better than text (welcoming empty states, onboarding, reassurance, confirmation), never as decoration.
2. **Design Every Interaction & Gesture:** Every interactive control must handle resting, pressed, hover, focus, selected, disabled, loading, success, error, restrained haptics, `>= 48×48dp` hit areas, rapid-tap protection (no accidental duplicate actions), and destructive-action protection/undo. Gestures must never conflict with OS navigation (`Predictive Back`) or scrolling, and must always have an accessible non-gesture alternative.
3. **Purposeful Motion & Visual Craftsmanship:** Use `AfterglowMotion` transitions (screens, tabs, `Hero` posters, details, search, bottom sheets/dialogs, Watchlist toggles, episode completion, theme changes, loading-to-ready) to convey continuity and cause-and-effect while honouring OS Reduced Motion. Audit spacing, typography, unobstructed `16:9` / `2:3` / `4:5` artwork framing (zero distortion, zero careless face/subject cropping, zero layout shift on load, designed missing-art fallbacks), safe areas, keyboard behaviour, and Dark/Light parity (*District by Zomato* is a quality bar, not a template to copy).
4. **Complete 10-State UX Coverage & Zero Developer Jargon:** Design every screen and major component across all 10 states: (1) first-time/empty, (2) populated, (3) loading, (4) error, (5) offline, (6) partial-data, (7) long-title/unusual-content, (8) small-screen, (9) `200%` large-text/accessibility, and (10) success/confirmation. Never expose raw exceptions, SQL/database terminology, or developer labels to users.
5. **UX Before Schema, Experience Testing & Shipping Gate:** Map user journeys, visual hierarchy, states, navigation/gestures, and reusable token-driven components *before* implementing schemas or screens. Test real journeys, rapid taps, keyboard/back behaviour, and **visually inspect rendered screenshots at realistic phone dimensions** (fixing visual regressions rather than blindly updating goldens). Do not declare any feature complete unless an experienced product-design team would ship it—and never cross milestone boundaries without explicit Product Owner approval.

---

## 6. Mandatory 8-Step Feature & Milestone Workflow

1. **Requirement Analysis** → 2. **UX & Interaction States** *(journeys, hierarchy, gestures, & all 10 UX states)* → 3. **Technical & Data/Sync Design** → 4. **Implementation Plan** → 5. **Implementation** → 6. **Automated & Experience Tests** *(including rendered screenshot inspection)* → 7. **Verification** (`dart format`, `flutter analyze`, `flutter test`, build check, 10-question UX shipping gate) → 8. **Documentation Sync**.

---

## 7. Documentation Index

- [`docs/FRONTEND_UX_MANDATE.md`](docs/FRONTEND_UX_MANDATE.md) — Permanent frontend engineering, interaction design, & 10-state UX quality mandate
- [`docs/PRODUCT_VISION.md`](docs/PRODUCT_VISION.md) — Approved product baseline, MVP scope, & local-vs-synced transparency
- [`docs/TECH_STACK_COMPARISON.md`](docs/TECH_STACK_COMPARISON.md) — Verified `2026-11-29` stable package matrix & Native vs. Web SQLite evaluation
- [`docs/decisions/ADR-001-frontend-framework.md`](docs/decisions/ADR-001-frontend-framework.md) — Approved Flutter ADR & technical guardrails
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) — 6-layer modularity, local-first auth/linking state machine, & TMDB gateway
- [`docs/DATABASE_DESIGN.md`](docs/DATABASE_DESIGN.md) — `account_user_id` SQLite + cloud Postgres schema, separated sync cursors/timestamps, RLS, & integrity risks
- [`docs/DESIGN_PHILOSOPHY.md`](docs/DESIGN_PHILOSOPHY.md) — *Ultraviolet Cinema* (*Night Premiere* & *Daylight Iris*) visual specification & District benchmark rules
- [`docs/DESIGN_SYSTEM_PLAN.md`](docs/DESIGN_SYSTEM_PLAN.md) — Semantic tokens, typography, motion, & MVP component catalogue
- [`docs/FEATURE_ROADMAP.md`](docs/FEATURE_ROADMAP.md) — 7 solo-developer MVP milestones (`M1–M7`) with acceptance criteria & tests
- [`docs/SECURITY_AND_PRIVACY.md`](docs/SECURITY_AND_PRIVACY.md) — Zero-Trust secrets, `RSA OAEP` + `AES-GCM` Keystore storage, RLS, & guarded sign-out
- [`docs/TESTING_STRATEGY.md`](docs/TESTING_STRATEGY.md) — 6-layer testing trophy & milestone CI gates
- [`docs/PLATFORM_STRATEGY.md`](docs/PLATFORM_STRATEGY.md) — Pragmatic Android-first execution & separate Web/Desktop considerations
- [`docs/RELEASE_AND_WEBSITE.md`](docs/RELEASE_AND_WEBSITE.md) — Official GitHub Pages website (`website/`), Android production signing secrets, & SemVer (`vX.Y.Z`) GitHub Actions release pipeline *(never commit keystores/secrets, never publish debug APKs as stable releases, and never advertise unshipped roadmap features on the website)*
