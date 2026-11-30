# Afterglow — Design System Specification (*Ultraviolet Cinema*)

> **Document Status:** Milestone 2 Design System Baseline (`v2.3 — 2026-11-29`)  
> **Colour Direction:** **Ultraviolet Cinema (*Night Premiere* `#0A0A0E` Dark & *Daylight Iris* `#F6F6FA` Light)** — **90/10 neutral-to-ultraviolet balance (provisionally approved)**

---

## 1. Three-Tier Semantic Token Architecture (`90/10` Balance)

All UI styling flows through immutable `ThemeExtension` classes (`AfterglowColors` and `AfterglowTypography`) plus `AfterglowSpacing` and `AfterglowMotion`:

| Semantic Token | Night Premiere (Dark) | Daylight Iris (Light) | Role & Contrast |
| :--- | :--- | :--- | :--- |
| `surfaceCanvas` | `#0A0A0E` | `#F6F6FA` | Primary screen canvas (`90%` neutral chroma). |
| `surfaceSubtle` | `#121218` | `#ECECF3` | Filter pills, icon button wells, recessed surfaces. |
| `surfaceCard` | `#16161E` | `#FFFFFF` | Integrated `16:9` hero stage footers, `2:3` poster footers, episode & search cards. |
| `surfaceSheet` | `#1E1E28` | `#F2F2F8` | Modal bottom sheets and menus. |
| `ambientGlowTop` | `rgba(42,27,99,0.32)` | `rgba(228,223,255,0.48)` | Subtle top-of-screen radial theatre crown (`AfterglowAmbientStage`). |
| `textPrimary` | `#F6F6FA` | `#111118` | Primary headlines & titles (**WCAG AAA `> 15:1`**). |
| `textSecondary` | `#B3B3C4` | `#454556` | Metadata, directors, subtitles (**WCAG AAA `>= 7.5:1`** across all surfaces). |
| `textTertiary` | `#9090A4` | `#5B5B6E` | Muted captions & TMDB attribution (**WCAG AA+ `>= 4.8:1`**). |
| `spotlightPill` / `spotlightOnPill` | `#F6F6FA` / `#0C0C12` | `#111118` / `#FFFFFF` | High-contrast neutral primary pill CTAs, active filter chips, and active Light-dock capsule (**`> 15:1`**). |
| `accentCue` / `accentOnCue` | `#5E3BEE` / `#FFFFFF` | `#502EE6` / `#FFFFFF` | Selective Royal Ultraviolet brand role (`10%` budget, **`>= 5.8:1`**). |
| `ratingStar` / `ratingStarIcon` | `#FFC44D` / `#FFB830` | `#965E00` / `#FFB830` | Cinema Gold star glyphs & tabular rating text (**`>= 4.8:1`**). |
| `statusCompleted` | `#34D997` | `#0E7850` | Watched episode checkmarks & completed progress bars (**`>= 4.8:1`**). |
| `borderHairline` | `rgba(255,255,255,0.11)` | `rgba(17,17,24,0.09)` | `1px` architectural card, poster, avatar, and glass edge definition. |
| `focusRing` | `#C4B5FF` | `#502EE6` | `2dp` keyboard / D-pad / Switch Access focus ring (**`>= 3.0:1`**). |

---

## 2. Artwork Ratios, Typography, Spacing & Navigation Rules

- **Approved Artwork Framing Rules:**
  - **Hero Spotlight (`16:9`, `21:9` on wide desktop):** Integrated cinematic spotlight stage keeping photography unobstructed and placing typography/CTAs inside the `surfaceCard` stage footer below the bottom dissolve so text never covers faces or key subjects.
  - **Movie, Series & Collection Cards (`2:3` Portrait):** Standardised on portrait `2:3` posters (`AfterglowAspectRatio.poster2x3`) across all movie, series, anime, Watchlist, Library, and curated collection cards.
  - **Episode Stills (`16:9` Landscape):** Used for *Continue Watching* and season episode rows (`LandscapeMediaCard`).
- **Approved Navigation Shell (`AdaptiveScaffold`):**
  - **Primary Destinations (4):** `Home`, `Search`, `Watchlist`, `Library` *(Discovery lives on `Home`; never replace `Watchlist` with `Explore`)*.
  - **Top-Right Avatar:** `Profile` is accessed via the top-right avatar action (`>= 48×48dp` touch target).
- **Bundled Fonts (OFL, offline-ready):**
  - `PlusJakartaSans` (`displayTitle` `30sp w800`, `headlineScreen` `24sp w700`, `sectionTitle` `19sp w700`, `titleItem` `16sp w600`, `cardTitle` `15sp w700`, `subtitleOriginal` `13sp w500`, `bodyProse` `15sp w400`, `labelControl` `13.5sp w600`, `microBadge` `11sp w700`).
  - `JetBrainsMono` (`metaTabular` `12sp w600` with `FontFeature.tabularFigures()`).
- **Spatial & Motion:** `4dp` grid; `radiusPosterGrid: 16dp`, `radiusCard: 18dp`, `radiusPosterHero: 24dp`, `radiusPill: 999dp`; `minTouchTarget: 48dp`; `90ms`/`180ms`/`220ms` motion tokens with automatic Reduced Motion compliance and zero sound effects.

---

## 3. Implemented Component Catalogue (`lib/design_system/components/`)

- [`AfterglowEclipseMark`](../lib/design_system/components/afterglow_brand_mark.dart) & [`AfterglowBrandLockup`](../lib/design_system/components/afterglow_brand_mark.dart) — Two-circle geometric eclipse emblem & tight-tracked sans-serif wordmark.
- [`AfterglowImage`](../lib/design_system/components/afterglow_image.dart) & [`AfterglowShimmerBlock`](../lib/design_system/components/afterglow_image.dart) — Aspect-ratio locks (`2:3`, `4:5`, `16:9`, `21:9`), TMDB size bucket selector (`w185`..`w1280`), `ResizeImage` decoded bitmap cap, `180ms` fade-in, and Reduced-Motion-safe shimmer skeleton.
- [`PosterCard`](../lib/design_system/components/poster_card.dart) — Unobstructed portrait `2:3` poster supporting `PosterCardStyle.integratedFooter` and `PosterCardStyle.fullBleedScrim`, tracking status badges (`watchlisted`, `watching`, `watched`, `paused`, `dropped`), personal rating / favourite / rewatch pills, merged `Semantics`, and `Hero` continuity.
- [`CollectionPosterCard`](../lib/design_system/components/poster_card.dart) (`MoodDiscoveryCard`) — Portrait `2:3` curated collection card dissolving a clean `surfaceCard` title crown into `2:3` film/series poster art.
- [`LandscapeMediaCard`](../lib/design_system/components/poster_card.dart) — `16:9` *Continue Watching* card with clean scene stills, `3dp` progress bar, and `48×48dp` watched check action.
- [`HalfStarScrubber`](../lib/design_system/components/half_star_scrubber.dart) — Interactive `0.5–5.0★` (`1..10` step) rating control supporting horizontal touch scrubbing, direct half-star taps, explicit `Clear` pill, keyboard arrow/delete handling, and `Semantics(slider: true)` (`>= 48×48dp`).
- [`AfterglowStateIllustration`](../lib/design_system/components/afterglow_empty_state.dart) & [`AfterglowEmptyStateCard`](../lib/design_system/components/afterglow_empty_state.dart) — Custom `CustomPainter` vector illustrations (`watchlistQueue`, `personalLibrary`, `viewingDiary`, `searchSpotlight`, `calmNotice`) paired with calm empty/recovery copy and primary/secondary pill CTAs.
- [`AfterglowFeedbackBannerOverlay`](../lib/design_system/components/afterglow_undo_bar.dart) — Floating confirmation, error, and `5s Undo` banner (`Semantics(liveRegion: true)`) anchored cleanly above the Floating Stadium Dock on shell tabs and near the bottom edge on standalone screens.
- [`AfterglowButton`](../lib/design_system/components/afterglow_buttons.dart), [`AfterglowFilterChip`](../lib/design_system/components/afterglow_buttons.dart), [`AfterglowIconButton`](../lib/design_system/components/afterglow_buttons.dart), & [`AfterglowAvatarButton`](../lib/design_system/components/afterglow_buttons.dart) — Full-pill, circular, and top-right Profile avatar controls (`>= 48×48dp`).
- [`AfterglowAmbientStage`](../lib/design_system/components/afterglow_surface_card.dart), [`AfterglowPremiereDivider`](../lib/design_system/components/afterglow_surface_card.dart), [`AfterglowSectionHeader`](../lib/design_system/components/afterglow_surface_card.dart), [`AfterglowSurfaceCard`](../lib/design_system/components/afterglow_surface_card.dart), & [`AfterglowBadge`](../lib/design_system/components/afterglow_surface_card.dart).
- [`AdaptiveScaffold`](../lib/design_system/components/adaptive_scaffold.dart) — Compact centered Floating Stadium Dock (`< 600dp`), Left Capsule Rail (`600–1024dp`), and Persistent Sidebar (`> 1024dp`) for `Home`, `Search`, `Watchlist`, and `Library`.
