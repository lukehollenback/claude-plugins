---
name: apple-design
description: Design standards for iOS and macOS apps per Apple's Human Interface Guidelines: typography, color, layout, copy, accessibility, widgets, platform adaptation. Use before building or changing any user-facing screen in an Apple-platform app.
---

# Design Standards — Apple Platforms

Design rules for macOS/iOS apps, distilled from Apple's
[Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines).
Code-level rules → the `swift-standards` skill.

---

## Use the Platform

- Standard components before custom ones: `Form`/`List` (grouped) for settings
  and collections, `NavigationStack` for hierarchy, toolbars for screen-level
  actions, sheets for interruptions, `ContentUnavailableView` for empty states.
- Custom controls must earn their place — they cost accessibility, familiarity,
  and future OS styling for free.
- One idea per screen. If a screen needs a legend to explain itself, split it.

## Typography

- Dynamic Type text styles only (`.title`, `.headline`, `.caption`) — never
  fixed point sizes except purely decorative glyphs.
- Establish hierarchy with text styles and `.secondary` color, not bolding
  everything.
- `minimumScaleFactor`/`lineLimit` are for genuinely constrained spaces
  (widgets, badges), not a substitute for layout that fits.

## Color & Symbols

- Semantic system colors (`.primary`, `.secondary`, `.tint`, `Color.accentColor`)
  so light/dark mode and vibrancy work for free. No hardcoded hex/gray literals.
- Color reinforces meaning but is never the only signal — pair it with a symbol,
  label, or position.
- SF Symbols for iconography, sized via font styles so they scale with text.
  Choose the filled/outline variant consistently within a context.

## Layout

- Respect safe areas and standard margins; let the system space form rows.
- Touch targets ≥ 44×44 pt on iOS; on macOS give windows a sensible
  `defaultSize` and minimum so content never crushes.
- Design for the smallest supported size first, then let content breathe at
  larger sizes — don't design at one window size and hope.
- Leave room for text to grow ~30% (localization, Dynamic Type). Nothing
  user-facing may truncate at default settings.

## Navigation & Structure

- Shallow hierarchies: primary content one tap from launch, management screens
  one level down, preferences behind a standard gear/settings entry point.
- Screen titles are short nouns in Title Case; a pushed screen's title matches
  the label that led to it.
- Never dead-end: every empty state says what it is and how to fill it.

## Sheets & Onboarding

- Sheets that end in a decision share one layout: scrolling content above, the
  primary action pinned beneath it, and the content fading into the actions
  instead of meeting them at a hard edge. The primary action is one large
  prominent button, the same size on every such sheet; the way out ("Not Now",
  "Maybe Later") is a quiet borderless button directly under it, pinned too —
  never buried at the end of the scroll.
- Lay such a sheet out over the whole sheet (page sizing; the large detent on
  iPhone) and ignore the keyboard safe area, so short content never leaves its
  buttons floating mid-screen and long content is never squeezed into the top.
- Launch-time sheets present one at a time in a declared priority order
  (welcome, then update news, then promos), and a promo never covers the
  welcome or a paywall. Each records that it was shown so it never fires twice.
- Multi-page onboarding carries a step indicator ("Step 2 of 4" to VoiceOver).
  Related asks share a page: a permission prompt and its sub-option are one
  switch on one page, not two sheets in a row.
- Ask for a permission in context, with one sentence on what the user gets,
  and always with a decline that leaves the app fully usable.

## Content

- Language the product teaches or quotes is shown as actually used by default.
  Content that can offend carries a badge on every surface it reaches
  (widgets, notifications, practice, detail views), and one setting hides it.
- Optional remote content (feeds, partner links) degrades silently when absent:
  offline or unpublished leaves the app exactly as it was. A new entry gets one
  introduction that teaches where it lives in the app and never links out.

## Writing

- **Title Case** for navigation titles, buttons, and menu items; **sentence
  case** for body text, descriptions, and footers.
- No trailing periods on titles, labels, or buttons; full sentences in body
  copy end with periods.
- Buttons are verbs describing the result ("Mark as Learned", "Play Again") —
  never "OK"/"Yes" for consequential actions.
- Talk like a person: contractions welcome, jargon and system-speak banned.
- The same concept keeps the same name everywhere in the app.

## Feedback & Safety

- Every action gets an immediate, visible result; anything slower than a beat
  shows a `ProgressView`.
- Destructive actions use `role: .destructive` and a confirmation that names
  the consequence ("This clears every seen and learned word. It can't be
  undone.").
- Celebrate meaningful progress (scores, completions) — briefly, without
  blocking the next action.

## Accessibility

- Icon-only controls carry a `Label` or `.accessibilityLabel` — a symbol is not
  a name.
- Everything works at the largest default Dynamic Type size and in both color
  schemes.
- Honor system settings: Reduce Motion (no gratuitous animation), Increase
  Contrast, VoiceOver traversal order that matches the visual order.

## Widgets

- A widget is one glanceable idea; every family (small → large) must be legible
  at arm's length. Add detail as the family grows — never shrink type to cram.
- Use `containerBackground` so the system can style the widget everywhere it
  appears (Home Screen, desktop, StandBy).
- Tapping deep-links into the app at the matching context, never to a generic
  launch screen.
- Timeline content must be self-sufficient — assume the app hasn't launched in
  days.

## Platform Adaptation

- One codebase, native feel on each platform: `.help()` tooltips and keyboard
  ergonomics on macOS; swipe actions and inline navigation bars on iOS.
- Gate platform-specific chrome (`navigationBarTitleDisplayMode`, window
  sizing) behind `#if os(...)` at the smallest scope.
- Verify every screen in three size contexts before shipping it: compact-width
  iPhone; regular-width (iPad, and a foldable opened — its sheets become
  centered form sheets shorter than the phone's); and macOS. "Compiles for
  both" is not "designed for both".
