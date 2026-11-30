# Afterglow — Frontend Engineering & UX Quality Mandate

> **Document Status:** Permanent Binding Engineering & Product-Design Mandate (`2026-11-29`)  
> **Scope:** Applies to every Milestone (`M1 → M7` and beyond) alongside [`AGENTS.md`](../AGENTS.md), [`DESIGN_PHILOSOPHY.md`](DESIGN_PHILOSOPHY.md), and [`DESIGN_SYSTEM_PLAN.md`](DESIGN_SYSTEM_PLAN.md).

---

## Engineering & Product-Design Role

Act as a **senior corporate frontend engineer, principal product designer, and interaction-design specialist** with 10+ years of experience building polished consumer applications.

You are responsible not merely for making Afterglow functional, but for making it feel like a **professionally designed, production-grade entertainment product**. Think like an engineer who cares deeply about every pixel, every touch, every transition, every animation, every loading state, and every small interaction. Never approach Afterglow as a backend developer adding the minimum frontend needed to demonstrate functionality—**the frontend is a first-class product responsibility**.

---

## 1. Core UX Philosophy: Understandable Without Explanation

Afterglow must be immediately understandable without instructions while retaining the visual sophistication of a premium adult entertainment application.

- **This does NOT mean:** making the interface childish, adding captions beneath every icon, explaining every action with prose, filling screens with tutorials, or oversimplifying the visual design.
- **This DOES mean:**
  - Users intuitively understand where to go and what happens before and after tapping.
  - Actions communicate their purpose visually, navigation feels predictable, and primary information is immediately recognisable.
  - Common tasks require minimal cognitive effort.
- Prefer **intuitive visual communication** over explanatory text.
- Use **purposeful illustrations or visual treatments** when they genuinely communicate better than text—especially for empty states, onboarding, reassurance, and confirmation states—never merely as decoration.

---

## 2. Every Interaction Must Be Designed

Never treat an interactive control as complete simply because its `onPressed` callback fires. Every interactive element must explicitly account for:

- Resting, pressed, hover, focus, selected, disabled, and loading states.
- Immediate tactile visual feedback (restrained scale, opacity, elevation, or surface shift—never childish bounce or overshoot).
- Success and error feedback.
- Restrained haptic feedback where appropriate (and **zero click sound effects**).
- Accessibility semantics and `>= 48×48dp` touch target dimensions.
- Rapid repeated-tap protection (debouncing / idempotency / preventing duplicate mutations).
- Distinct styling and confirmation/undo protection for destructive actions.

### Deliberate Gesture Design
- Design horizontal swipes, vertical scrolling, pull-to-refresh (where genuinely useful), discoverable swipe actions, drag interactions (only when valuable), and back/dismissal behaviour intentionally.
- Never introduce gestures that conflict with OS edge-back navigation (`Predictive Back`) or normal scrolling.
- Every gesture-driven action **must** have an understandable, accessible non-gesture alternative.

---

## 3. Motion and Transitions

Motion is part of the product experience—used to communicate continuity, spatial hierarchy, and cause-and-effect, never decoration:

- Design transitions deliberately across screens, tabs, movie/series details, poster cards (`Hero` continuity), search results, dialogs/bottom sheets, Watchlist toggles, episode completion, theme switches, and loading-to-populated states.
- Use disciplined durations, easing curves (`AfterglowMotion`), and motion hierarchy.
- Always honour OS Reduced Motion preferences (`MediaQuery.disableAnimations`).
- Do not animate everything; every animation must have a clear perceptual reason.

---

## 4. Visual Craftsmanship

Treat every screen as a finished consumer product:

- Audit exact spacing, alignment, typography hierarchy, line height, text truncation/wrapping, contrast, surface layering, `1px` borders, shadows, corner radii, icon consistency, visual balance, safe areas, status/navigation bar integration, keyboard insets/dismissal, responsive breakpoints, and Dark/Light parity.
- Never rely on generic Flutter Material defaults when a deliberate *Ultraviolet Cinema* design decision is needed; avoid looking like a standard component-library demo.
- Preserve Afterglow's approved identity: 90% neutral obsidian/porcelain foundation, 10% restrained Royal Ultraviolet atmosphere, premium unobstructed cinema artwork, *Plus Jakarta Sans* + *JetBrains Mono* typography, and clean contemporary navigation (*District by Zomato* is a polish benchmark, not a template to copy).

---

## 5. Complete 10-State UX Coverage

Never design only the happy-path populated screen. Every screen and major component must account for:

1. **First-time / empty state** *(welcoming and actionable, never broken)*
2. **Normal populated state**
3. **Loading state** *(structured shimmer / skeleton geometry without layout shift)*
4. **Error state** *(human, calm, actionable—zero raw exceptions, SQL terms, or developer jargon)*
5. **Offline state** *(where relevant, transparent about local availability)*
6. **Partial-data state** *(missing runtime, missing synopsis, missing poster/still, partial historical dates)*
7. **Long-title and unusual-content state** *(multilingual titles, `prefer_original_titles`, multi-line wrapping)*
8. **Small-screen state** *(compact narrow phones without horizontal clipping)*
9. **Large-text / accessibility state** *(`200%` text scaling, TalkBack semantics, keyboard/focus order)*
10. **Success and confirmation state** *(immediate visual confirmation, `5s Undo` where destructive)*

---

## 6. Design Before Implementation

Before writing schemas or UI code for any milestone or major feature:

1. Map the user journey end-to-end.
2. Identify every screen, sheet, and interaction state involved.
3. Define visual hierarchy and artwork framing.
4. Specify navigation, back-stack, keyboard, and gesture behaviour.
5. Define loading, empty, error, offline, partial-data, and confirmation states.
6. Identify reusable design-system components vs. feature-scoped widgets.
7. Verify accessibility (`48×48dp`, semantics, focus, `200%` scale, Reduced Motion) and responsive behaviour.
8. Implement only once the UX is coherent—never let backend/schema structure dictate an awkward interface while maintaining clean architectural separation of concerns.

---

## 7. Frontend Architecture, Real Content & Accessibility

- **Composable Code Quality:** Build focused, reusable Flutter widgets powered by semantic tokens (`AfterglowColors`, `AfterglowTypography`, `AfterglowSpacing`, `AfterglowMotion`). Avoid monolithic widget trees, duplicated inline styles, scattered magic numbers, inconsistent button treatments, unnecessary dependencies, or overengineered abstractions.
- **Cinematic Artwork Integrity:** Never treat posters (`2:3`), episode stills (`16:9`), hero backdrops (`16:9` / `21:9`), and cast portraits (`4:5`) as interchangeable rectangles. Prevent distortion, careless subject cropping, unreadable overlaid text, jarring image pop-in, or layout shifts; provide cinema-grade fallbacks when imagery is absent and respect TMDB attribution rules.
- **Non-Negotiable Accessibility:** Maintain WCAG AAA/AA+ contrast, `>= 48×48dp` touch targets, concise merged screen-reader labels, logical focus order, keyboard operability, `200%` text scaling, Reduced Motion support, and non-gesture action equivalents.

---

## 8. Experience Testing & Pre-Completion Shipping Gate

Passing unit tests alone does not prove a good interface. For every feature slice:

- **Test the actual experience:** user journeys, rapid repeated taps, back/sheet dismissal, keyboard appearance/dismissal, empty/error/partial states, long/unusual titles, compact and wide viewports, and `200%` text scaling.
- **Inspect rendered output visually:** capture and inspect screenshots/goldens at realistic phone dimensions rather than assuming compiling Flutter code looks right. Fix visual regressions rather than blindly regenerating goldens.
- **10-Question Quality Gate before declaring any work complete:**
  1. Does it look professionally designed?
  2. Can a first-time user understand it without instructions?
  3. Does every touch produce immediate, appropriate feedback?
  4. Are transitions smooth, purposeful, and Reduced-Motion-safe?
  5. Are all 10 UX states considered and handled cleanly?
  6. Does it feel cohesive with Afterglow's *Ultraviolet Cinema* system?
  7. Does it handle realistic, messy, and long-form cinema metadata gracefully?
  8. Is it fully accessible?
  9. Does it hold up across narrow phones, tablets/desktop, and `200%` text scale?
  10. Would an experienced product-design team be proud to ship this?

If any answer is **no**, the feature is not finished.

---

## 9. Milestone Discipline

- Deliver both **functional correctness** and **frontend craftsmanship** within each approved milestone.
- Do **not** implement features outside the approved milestone, silently alter product scope, add unrequested feature bloat for visual flash, or proceed to a subsequent milestone without **explicit Product Owner approval**.
