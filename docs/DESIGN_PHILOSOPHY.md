# Afterglow — UI/UX Design Philosophy (*Ultraviolet Cinema*)

> **Document Status:** Milestone 1 Approved Design Baseline (`v2.2 — 2026-11-29`)  
> **Visual Direction:** **Ultraviolet Cinema (*Night Premiere* `#0A0A0E` Dark & *Daylight Iris* `#F6F6FA` Light)** *(90/10 neutral-to-ultraviolet colour system provisionally approved)*  
> **Primary Polish Benchmark:** **District by Zomato** (`v2.82`) — studied for surface hierarchy, artwork primacy, colour restraint, and floating dock ergonomics while preserving Afterglow's cinema, television, and anime identity.  
> **Companion Specification:** [`docs/DESIGN_SYSTEM_PLAN.md`](file:///home/antigravity/docs/DESIGN_SYSTEM_PLAN.md)

---

## 1. Approved Milestone 1 Product & Visual Decisions

1. **90/10 Colour System (Provisionally Approved):**
   - **90% Neutral Obsidian & Porcelain Chrome:** `#0A0A0E` / `#16161E` in *Night Premiere* (Dark) and `#F6F6FA` / `#FFFFFF` in *Daylight Iris* (Light), paired with `1px` `borderHairline` edges and high-contrast neutral `spotlightPill` CTAs (`#F6F6FA` Pearl on Dark, `#111118` Obsidian on Light).
   - **10% Disciplined Royal Ultraviolet Atmosphere:** `#5E3BEE` / `#502EE6` (`AfterglowAmbientStage` radial top crown glow, `AfterglowEclipseMark` corona gradient, and selective brand accents)—never over-applied across ordinary chips, links, badges, progress bars, or bookmark icons.
2. **Hero Spotlight & Portrait `2:3` Collection Artwork (Approved):**
   - **Integrated `16:9` Cinematic Spotlight:** Approved for Home hero features, strictly requiring **unobstructed artwork** where text and controls sit inside the integrated `surfaceCard` stage footer (`#16161E` Dark / `#FFFFFF` Light) and never cover faces or key visual subjects.
   - **Portrait `2:3` Posters for Movie & Series Collection Cards:** All movie, series, anime, and themed collection rails/grids use portrait `2:3` poster framing (`AfterglowAspectRatio.poster2x3` — both `PosterCardStyle.integratedFooter` with aligned 2-line titles and `PosterCardStyle.fullBleedScrim`, plus `2:3` curated collection cards).
   - **Clean `16:9` Episode Stills:** Reserved for *Continue Watching* and episode-level tracking using watermark-free scene stills.
3. **Primary Navigation & Top-Right Profile Avatar (Approved):**
   - Primary navigation (`AdaptiveScaffold`: compact centered Floating Stadium Dock on `< 600dp`, Left Capsule Rail on `600–1024dp`, Persistent Sidebar on `> 1024dp`) uses **exact four primary destinations**:
     1. **`Home`** *(Primary home for Discovery + Continue Watching)*
     2. **`Search`** *(Instant local + catalogue search)*
     3. **`Watchlist`** *(Dedicated personal tonight/watch-next queue)*
     4. **`Library`** *(Tracked movies, series, favourites, and statuses)*
   - **`Profile` Access:** Kept accessible through the **top-right avatar** in the header bar. `Watchlist` is never replaced with a separate `Explore` tab because Discovery belongs primarily on `Home`.
4. **Contemporary Sans-Serif Typography & Geometric Brand Mark:**
   - Bundled variable **Plus Jakarta Sans** across display headlines, section headers, multi-line poster titles, controls, and synopses + **JetBrains Mono** (`tabularFigures`) for years, ratings, and `S02 · E05` episode codes (zero magazine serifs).
   - Custom [`AfterglowEclipseMark`](file:///home/antigravity/lib/design_system/components/afterglow_brand_mark.dart) two-circle optical eclipse emblem legible down to `18×18dp` with zero generic sparkle icons.

---

## 2. Screen-by-Screen Information Architecture

| Destination / Entry | Primary Role & Visual Execution |
| :--- | :--- |
| **1. `Home` *(Tab 1)*** | Primary Discovery destination: category filter pills, unobstructed integrated `16:9` *In The Spotlight* hero stage, `16:9` *Continue Watching* episode rail, and curated portrait `2:3` movie, series, collection, and anime shelves. |
| **2. `Search` *(Tab 2)*** | Architectural pill search bar, medium filter pills, quick-search suggestions, and compact `1px`-rimmed `2:3` poster result rows with instant Watchlist bookmarking. |
| **3. `Watchlist` *(Tab 3)*** | Dedicated personal queue of `2:3` movie and series posters to watch next, with cinema-literate empty state and shimmer skeleton loading states. |
| **4. `Library` *(Tab 4)*** | Organised personal collection of tracked movies, series, completed titles, and favourites in responsive `2:3` poster grids/lists. |
| **5. `Profile` *(Top-Right Avatar)*** | Personal counts, local-only vs. cloud-synced transparency (*"Stored on this device"*), *Night Premiere* / *Daylight Iris* / *System* theme controls, original-title & spoiler preferences, and JSON backup export. |

---

## 3. Sensory & Accessibility Guardrails

- **WCAG 2.2 AAA** (`>= 7.0:1`) for primary and secondary text across all 4 surface tiers in both Dark and Light themes; **AA+** (`>= 4.5:1`) for tertiary captions, buttons, and status tokens.
- **`>= 48×48dp`** interactive touch targets, non-colour-only selection indicators, **`200%` text-scale resilience**, **zero click sound effects**, zero artificial waits, and full `MediaQuery.disableAnimations` Reduced Motion support.
