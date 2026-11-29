# Afterglow — Product Vision & Approved MVP Scope

> **Document Status:** Final Pre-Implementation Baseline (v1.2 — `2026-11-29`)  
> **Project Phase:** Planning Complete — Awaiting Explicit Approval to Begin Milestone 1 Scaffolding  
> **Initial Release Target:** Android (Architected cleanly for future iOS, Web, Windows, macOS, and Linux)

---

## 1. Product Identity

**Afterglow** is a personal cinema and television companion for people who genuinely love films and series. It helps viewers discover worthwhile titles, maintain an organised personal library, queue their watchlist, celebrate favourites, track episode-by-episode television progress, log viewings and rewatches with honest historical dates, and record personal ratings—all within an interface that feels curated, lively, tactile, and enjoyable during the most ordinary daily interactions.

### Non-Negotiable Product Priority Order
1. **Exceptional UI/UX** *(Primary product requirement and core engineering responsibility)*
2. **Excellent usability and interaction design**
3. **Reliable and intuitive movie / TV tracking**
4. **Performance and responsiveness**
5. **Cross-platform architecture**
6. **Scalability, maintainability (for a solo developer), and security**

---

## 2. Approved Product & Scope Decisions (`v1.0 MVP Baseline`)

Following architecture and product refinement, the decisions below form the **approved baseline** for MVP implementation:

| Area | Approved Decision |
| :--- | :--- |
| **Visual Identity & Navigation** | **Ultraviolet Cinema (*Night Premiere* `#0A0A0E` Dark & *Daylight Iris* `#F6F6FA` Light)** — provisionally approved **90/10 neutral-to-ultraviolet** balance, unobstructed integrated `16:9` hero spotlight, portrait `2:3` movie/series collection posters, and four primary destinations (**`Home`**, **`Search`**, **`Watchlist`**, **`Library`**) with **`Profile`** in the top-right avatar. |
| **Onboarding & Data Ownership** | **Local-first zero-account onboarding:** users can immediately browse, search, build their library, rate titles, and track episodes locally without creating an account. Creating/signing into a Supabase account is optional and unlocks **cloud backup & multi-device synchronisation** without ever silently discarding local data. |
| **Metadata Strategy** | **TMDB** as the sole active MVP Movie & TV metadata source (via a server-side Supabase Edge gateway enforcing secret isolation & TMDB attribution), isolated behind a clean `CatalogueProvider` abstraction and internal canonical `media_works.id` UUIDs. |
| **Personal Ratings** | **Included in MVP:** Personal half-star ratings (`0.5–5.0★`, stored as exact integer steps `1..10`). |
| **Private Viewing Reflections** | **Deferred Post-MVP (Stage 2):** Keeping MVP logging fast, focused, and achievable for a solo developer. |
| **Watch Logs & Date Precision** | **Included in MVP:** Multiple watch logs per title (rewatches) and flexible historical date precision (`Exact Date`, `Month & Year`, `Year Only`, or `Watched in Past` with **zero fabricated calendar dates**). |
| **Episode Spoiler Protection** | **Included in MVP:** Unwatched episode stills and synopses beyond the viewer's current episode progress are veiled by default (`SpoilerGuard`), toggleable on tap or in Preferences. |
| **Original-Title Display** | **Included in MVP:** User preference to display original-language titles prominently alongside localised titles. |
| **Social & Community Features** | **Deferred / Excluded from MVP:** Public profiles, following friends, social feeds, community reviews, metadata contribution queues, and badges remain unapproved future possibilities. |

---

## 3. Final MVP vs. Post-MVP Feature Matrix

| Capability | Status | Release Target |
| :--- | :--- | :--- |
| **Local-First Onboarding (No Mandatory Account Wall)** | **Approved MVP** | Milestone 2 / 6 |
| **Home / Discovery (Curated Movie & TV Rails + *Continue Watching* Shelf)** | **Approved MVP** | Milestone 3 / 5 |
| **Unified Search (Instant Local Library + Debounced TMDB Search)** | **Approved MVP** | Milestone 3 |
| **Movie Browsing, Genre Browsing & Movie Detail Page** | **Approved MVP** | Milestone 3 / 4 |
| **TV Series Browsing & TV Series Detail Page** | **Approved MVP** | Milestone 3 / 5 |
| **Personal Library, Watchlist & Favourites** | **Approved MVP** | Milestone 2 |
| **Personal Half-Star Ratings (`0.5–5.0★`)** | **Approved MVP** | Milestone 2 / 4 |
| **Watch History, Rewatches & Non-Fabricated Historical Dates** | **Approved MVP** | Milestone 2 / 4 |
| **Episode-Level Tracking & Unwatched Episode Spoiler Protection** | **Approved MVP** | Milestone 5 |
| **Personal Profile, Original-Title Preference & Local JSON Export** | **Approved MVP** | Milestone 4 |
| **Optional Supabase Account Creation, Linking & Multi-Device Sync** | **Approved MVP** | Milestone 6 |
| **Private Viewing Reflections (Personal Notes)** | **Approved Post-MVP** | Stage 2 |
| **Personal Collections (Custom Ranked/Themed Lists)** | **Backlog Post-MVP** | Stage 2 |
| **Activity Heatmap, Personal Statistics & Shareable Visual Cards** | **Backlog Post-MVP** | Stage 2 |
| **Android Home-Screen Widgets (Jetpack Glance)** | **Backlog Post-MVP** | Stage 3 |
| **Smarter Recommendations & Advanced Faceted Filtering** | **Backlog Post-MVP** | Stage 3 |
| **Dedicated Anime / Alternate-Order Providers (AniList / TVDB)** | **Conditional Future** | Only if real usage demonstrates TMDB gaps |
| **iOS, Web (Wasm) & Desktop (Windows, macOS, Linux) Clients** | **Planned Expansion** | Stage 3 – 4 |
| **Social Graph, Feeds, Community Reviews & Metadata Contributions** | **Deferred Future Possibility** | Requires explicit future product approval |

---

## 4. Local-Only vs. Cloud-Synced Data Transparency

Afterglow treats user trust and data ownership as core product UX:
- **Local-Only Mode (Default on First Launch):** Library entries, watchlist items, favourites, ratings, watch logs, episode progress, and preferences are stored strictly inside the device's local SQLite database (`account_user_id IS NULL`). Nothing is uploaded to cloud user tables. The Profile screen clearly indicates *"Stored on this device only"* alongside a non-intrusive *"Back up & sync with an account"* option and a **Local JSON Backup Export** tool so local-only users remain empowered.
- **Cloud-Synced Mode (After Account Creation / Sign-In):** Data is backed up to the user's private Supabase PostgreSQL rows under strict owner-only RLS (`(SELECT auth.uid()) = user_id`) and synchronised across devices, while remaining 100% readable and writable offline via the local SQLite database and outbox queue.
