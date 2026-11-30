# Afterglow — Final System, Local-First Auth & Sync Architecture

> **Document Status:** Final Approved Architectural Baseline (v1.2 — `2026-11-29`)  
> **Scope:** Six-Layer Modularity, Local-First Zero-Account Onboarding, Account Linking & Sync Engine, Simplified TMDB Gateway, & Realistic Performance Engineering

---

## 1. Pragmatic Six-Layer Modularity

Afterglow enforces clean dependency direction inward toward pure Dart domain models while avoiding speculative abstractions, single-line pass-through `UseCase` classes, or premature native platform channels:

```mermaid
flowchart TD
    subgraph UI["1. Presentation Layer"]
        Screens["Feature Screens & GoRouter Shell (Home / Search / Watchlist / Library + Top-Right Profile)"]
        DesignSys["Ultraviolet Cinema Design System (90/10 Semantic Tokens & Components)"]
    end

    subgraph App["2. Application Logic Layer"]
        Notifiers["Riverpod Notifiers & Multi-Step Tracking Workflows"]
    end

    subgraph Domain["3. Domain Layer (100% Pure Dart)"]
        Models["Entities & Value Objects (MediaWork, HalfStarRating, FlexibleWatchDate)"]
        Rules["Domain Rules (Episode Progress, Spoiler Policy, Merge Rules)"]
        Ports["Repository Contracts"]
    end

    subgraph Data["4. Data & Sync Layer"]
        Repos["Local-First Repositories (account_user_id Scoped)"]
        SQLite["Local SQLite (Drift + drift_flutter) & Sync Outbox"]
        Sync["SyncCoordinator & AccountLinkMigrator"]
    end

    subgraph External["5. External Integrations Layer"]
        Supa["Supabase Client (Auth, PostgREST, RPCs)"]
        Gateway["Supabase Edge Function: catalogue-gateway (TMDB Primary)"]
    end

    subgraph Platform["6. Platform Capabilities"]
        BuiltIn["Flutter Built-In OS APIs (Edge-to-Edge, Predictive Back, Haptics)"]
        Vault["Encrypted Session Storage (flutter_secure_storage)"]
    end

    UI --> App
    UI --> DesignSys
    App --> Domain
    Data --> Domain
    Data --> External
    Data --> Vault
    UI --> BuiltIn
```

### Key Architectural Guardrails
- **Zero Direct DB/Network Calls in Presentation:** Widgets and screen controllers never import `supabase_flutter`, `drift` SQL statements, or HTTP clients.
- **No Cross-Feature Imports:** Feature directories under `lib/features/<feature>/` communicate only through shared domain types in `lib/core/domain/`.
- **No Premature Native Bridges in MVP:** MVP relies on standard Flutter 3.50 platform support (`SystemChrome` edge-to-edge, AndroidManifest Predictive Back + `PopScope`, `HapticFeedback`, `flutter_secure_storage`, and `supabase_flutter`'s internal `app_links`). Custom Kotlin `MethodChannel` bridges (such as Stage 3 Jetpack Glance Home-Screen Widgets) will be added **only** when those features are implemented.

---

## 2. Local-First Onboarding, Authentication & Account Linking Strategy

Offline caching alone does **not** solve synchronisation or account lifecycle transitions. Afterglow is designed from day one around **local-first ownership with explicit, optional upgrade to cloud backup and multi-device sync**.

### 2.1 Evaluating Supabase Approaches: Anonymous Auth vs. True Device-Local Mode

| Approach | How It Works | Critical Trade-Offs & Failure Modes | Verdict |
| :--- | :--- | :--- | :---: |
| **Option A: Supabase Anonymous Sign-In (`signInAnonymously` → `linkIdentity`)** | Creates a cloud `auth.users` row (`is_anonymous = true` JWT claim) on first app launch and syncs immediately. | 1. **Fails offline on first launch** (cannot mint a cloud JWT without network).<br>2. **Breaks when signing into an *existing* account:** `linkIdentity` cannot merge an anonymous `auth.users` UUID into an already-registered email/OAuth `auth.users` UUID, orphaning the device's data unless custom cross-user server merges are built anyway.<br>3. **Database & bot bloat:** Requires CAPTCHA friction on first launch and stale-anonymous-user deletion jobs that risk wiping returning local users.<br>4. **Privacy surprise:** Uploads data to the cloud even when a user chose not to create an account. | **Rejected** |
| **Option B: True Device-Local SQLite (`account_user_id IS NULL`) + Explicit Permanent Account Sync** | App launches immediately into a local SQLite workspace (`account_user_id IS NULL`). Cloud tables are touched **only** when the user chooses to create or sign into a permanent Supabase account (`Email OTP / Password / Google OAuth`). | 1. Works **100% offline from first launch** with zero CAPTCHA or sign-up wall.<br>2. Zero orphan anonymous rows in `auth.users`.<br>3. Clean, honest privacy boundary between local-only and cloud-backed data.<br>4. Never mixes literal `'local'` strings into UUID columns (`account_user_id` is `NULL` locally or a valid 36-char account UUID). | **Selected** |

### 2.2 Local-Only vs. Cloud-Synced Distinction
- **Local-Only Mode (`account_user_id IS NULL`):**
  - All library entries, watchlist items, favourites, `0.5–5.0★` ratings, watch logs, episode progress, and preferences live solely inside local Drift SQLite. `sync_outbox` remains inactive.
  - Read-only movie/TV browsing and search still work seamlessly via `catalogue-gateway` (authenticated with the public `SUPABASE_ANON_KEY` + server-side IP rate limiting and caching, keeping `TMDB_API_READ_TOKEN` strictly on the server).
  - Profile clearly shows *"Stored on this device only"*, offers a **Local JSON Backup Export**, and provides a calm *"Create Account / Sign In for Cloud Backup"* action.
- **Synced Cloud Mode (`account_user_id = '<supabase_user_uuid>'`):**
  - All local reads and writes remain instantaneous against SQLite (`< 5 ms`), while every mutation atomically appends an idempotent operation to `sync_outbox` and syncs bidirectionally with Supabase PostgreSQL.

### 2.3 Safe Account Transitions (Never Silently Discarding Local Data)

```mermaid
stateDiagram-v2
    [*] --> LocalOnly: First Launch (account_user_id IS NULL)
    LocalOnly --> ClaimAndUpload: Create New Account (U1)
    ClaimAndUpload --> SyncedU1: Atomic SQLite claim (NULL -> U1) + Outbox Upload

    LocalOnly --> ConflictPrompt: Sign In to Existing Account (U1) when local data > 0
    ConflictPrompt --> MergeIntoU1: User selects "Merge Device Data into Account"
    ConflictPrompt --> IsolateAndSwitch: User selects "Keep Separate / Export Backup First"
    MergeIntoU1 --> SyncedU1
    IsolateAndSwitch --> SyncedU1: Local-only rows preserved untouched (account_user_id IS NULL)

    SyncedU1 --> SignOutCheck: User taps Sign Out
    SignOutCheck --> WarnUnsynced: If sync_outbox has pending edits
    SignOutCheck --> SignOutOptions: If sync_outbox is empty
    WarnUnsynced --> SignOutOptions: Sync Now / Export JSON / Proceed Explicitly
    SignOutOptions --> LocalOnly: Clear U1 device cache OR copy snapshot to NULL local workspace
```

1. **Creating a Brand-New Account (`Local → New U1`):** Inside one SQLite transaction, all `account_user_id IS NULL` rows update to `account_user_id = U1` and enqueue initial-sync batches into `sync_outbox`. Zero data is lost even if connectivity drops mid-upload.
2. **Signing Into an Existing Account (`Local → Existing U1`):**
   - If `account_user_id IS NULL` has `0` tracked items, switch directly to `U1` and pull `U1`'s cloud snapshot.
   - If `account_user_id IS NULL` has `> 0` tracked items, **pause and ask the user explicitly**:
     - **Option 1 — *Merge This Device's Library into My Account*:** Pulls `U1`'s cloud data into a staging transaction, merges `local` + `U1` using deterministic non-destructive union rules (preserving all favourites, unioning distinct watch logs, taking newer ratings/statuses), moves merged rows to `U1`, and pushes net-new deltas via `sync_outbox`.
     - **Option 2 — *Switch to My Cloud Account Without Merging*:** Leaves `account_user_id IS NULL` rows intact in SQLite (recoverable or exportable as JSON) and activates `account_user_id = U1` cleanly.
3. **Signing Out or Switching Accounts (`U1 → Local` or `U1 → U2`):**
   - Before signing out, Afterglow checks `sync_outbox WHERE account_user_id = U1`. If unsynced offline mutations exist, a warning sheet offers **Retry Sync Now**, **Export Local Backup**, or **Discard Unsynced Offline Edits & Sign Out**.
   - On clean sign-out, the user chooses either *"Remove account cache from this device"* (recommended on shared devices; cloud copy remains safe) or *"Keep a local-only copy on this device"*.

---

## 3. Simplified Metadata Strategy (`TMDB` Primary + Image Placeholder Strategy)

1. **TMDB Primary Adapter:** Only `TmdbProviderAdapter` is active in MVP inside `supabase/functions/catalogue-gateway`, keeping `TMDB_API_READ_TOKEN` off client binaries and enforcing TMDB attribution.
2. **Placeholder vs. `ThumbHash` Generation & Delivery Strategy (No Premature Pipeline in M1):**
   - TMDB API payloads do **not** provide `ThumbHash` strings natively. Generating `ThumbHash` requires server-side fetching and pixel decoding of `w92` thumbnail images inside `catalogue-gateway` (adding Edge CPU/latency and an image-decoder dependency) plus a client-side `ThumbHash` decoder package.
   - Therefore, **Milestone 1 and baseline MVP do not introduce a `ThumbHash` package or image-processing pipeline.** `AfterglowImage` renders a clean, zero-dependency tonal placeholder (`surfaceSubtle` framed by `1px` `borderHairline`) that crossfades smoothly (`180ms`) once the responsive TMDB image decodes. Nullable `*_thumbhash` schema columns remain optional hooks if server-side encoding is ever justified later.
3. **Canonical Internal Identity:** All local SQLite and cloud PostgreSQL tracking tables reference `media_works.id` (UUID), while `external_media_refs` maps `('tmdb', external_id, media_scope)` alongside passive `imdb_id` / `tvdb_id` references returned free inside TMDB's `?append_to_response=credits,external_ids`.
4. **Deferred Secondary Providers:** No TVDB, AniList, or MyAnimeList integrations are built in MVP; anime films and standard seasonal anime series work via TMDB metadata (`original_title` + animation/country metadata), with secondary providers reconsidered later only if real usage demonstrates clear gaps.

---

## 4. Realistic Performance & Storage Engineering

1. **Impeller Discipline (Not a Magic Frame-Rate Guarantee):** Impeller removes shader-compilation hitches via AOT shaders, **it does not guarantee 60fps or 120fps**. Smooth scrolling requires:
   - Responsive TMDB image sizing (`w185`, `w342`, `w500`, `w780`, `w1280`) + mandatory `ResizeImage` (`memCacheWidth`) decoded bitmap caps inside `AfterglowImage`.
   - Avoiding `BackdropFilter` blurs inside scrolling lists (reserving blur strictly for static `SpoilerGuard` thumbnails and modal sheet scrims).
   - Granular Riverpod `.select(...)` subscriptions, targeted SQLite streams (`watchDiscoveryFeed`, `watchPersonalLibraryItems`, `watchViewingDiary`, single-work `watchTrackedItem`), and lazy `CustomScrollView` slivers so large cached catalogues never rebuild unrelated screens or eagerly lay out offscreen posters.
2. **Separate Native vs. Web Storage Reality:** MVP targets native Android SQLite (`dart:ffi` background isolate via `drift_flutter`). Although `flutter build web` compiles cleanly to guard cross-platform presentation code against `dart:io` leaks, runtime browser SQLite persistence (`sqlite3.wasm` + `drift_worker.js` + `OPFS`/`COOP`/`COEP` vs. `IndexedDB` eviction, plus browser HTTP image caching) is **not** bundled yet and will be engineered and tested separately before Stage 3 Web release.
