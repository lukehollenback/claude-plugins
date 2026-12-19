---
name: swift-standards
description: Swift and SwiftUI coding standards: naming, value types, optionals, concurrency, SwiftUI structure, localization, persisted state, Xcode gotchas. Use before writing or editing any .swift file or Xcode project file.
---

# Coding Standards — Swift

Swift-specific rules layered on the spec-driven core rules. They follow Apple's
[API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/) and
current platform conventions. Design rules → the `apple-design` skill.

---

## Formatting

- Xcode defaults: 4-space indentation, opening brace on the declaration line.
- One blank line between declarations; none at the start or end of a scope.
- Keep lines readable (~120 columns). Break long argument lists one-per-line.

## Naming

| Construct              | Convention                 | Example                          |
| ---------------------- | -------------------------- | -------------------------------- |
| Types, protocols       | UpperCamelCase             | `WordRepository`, `Identifiable` |
| Variables, functions   | lowerCamelCase             | `filteredWords`, `markLearned()` |
| Enum cases             | lowerCamelCase             | `.fourHourly`                    |
| Booleans               | `is`/`has`/`can` prefix    | `isLearned`, `canBuildRound`     |
| Acronyms               | uniform case               | `wordID`, `jsonDecoder`          |

- Name for **clarity at the point of use**: `word(withID:)`, not `getWord(_:)`.
- Methods with side effects read as verbs (`markSeen`); non-mutating variants as
  nouns or past participles (`sorted`, `filtered`).
- No abbreviations that save two characters and cost a lookup.

## Files & Organization

- One primary type per file, file named after it (`WordStore.swift`).
- Group by feature/screen, not by kind. Small helper types private to a feature
  live in that feature's file, not in a grab-bag `Utils.swift`.
- `// MARK: -` sections in files longer than one screen.
- Types shared across targets (app, widget, tests) live in a `Shared/` group and
  must stay free of unnecessary framework dependencies (no SwiftUI in model files).
- In a hand-maintained `.xcodeproj`, a file every target compiles needs an entry
  in every target's Sources phase; a shared type the widget references but the
  widget target doesn't compile fails only when the widget links. Build the app
  scheme after any project-file edit — the test scheme alone never builds the
  widget.

## Value Types First

- Default to `struct` and `enum`. Use `class` only for identity, shared mutable
  state, or framework requirements — and mark it `final` unless designed for
  subclassing.
- Model data as `Codable` value types; map non-Swift JSON keys with explicit
  `CodingKeys` rather than renaming fields.
- Prefer `let`. A `var` is a claim that something mutates — make it true.

## Optionals & Failure

- Never force-unwrap (`!`) or force-try (`try!`) in production paths. The single
  exception is fail-fast bootstrapping of bundled, build-verified resources —
  and it must carry a comment saying why crashing is correct.
- `guard let` early-exit over nested `if let` pyramids.
- Don't return optional collections — return an empty collection.
- Errors are typed (`enum ... : Error`) with actionable descriptions. `try?` only
  where the fallback genuinely doesn't care why it failed, stated in a comment.

## Concurrency

- `async/await` and structured concurrency only. No new `DispatchQueue` or
  completion-handler code.
- UI-facing state is `@MainActor`. Types crossing concurrency boundaries are
  `Sendable`.
- Never block: `Task.sleep`, not `Thread.sleep`.

## SwiftUI

- Views are small and composed. When `body` stops fitting on a screen, extract
  subviews or private computed `some View` properties.
- State ownership: `@State private` for view-local, `@Binding` passed down,
  one observable object injected at the root (`@EnvironmentObject` /
  `@Environment`) for app state. Views never own business logic — they call it.
- Selection, scoring, filtering, and other logic live in plain testable types
  with injected dependencies (random sources, `UserDefaults` suites, clocks).
- Every nontrivial view has a `#Preview` (inside `#if DEBUG` when it needs
  sample data helpers).
- Platform divergence: `#if os(...)` at the smallest possible scope — around a
  modifier or inside a small `ViewModifier`/extension, never around whole views
  that mostly agree.
- Use semantic modifiers over hardcoded values: `.font(.headline)` not
  `.font(.system(size: 17))`, `.foregroundStyle(.secondary)` not gray literals.
- A `NavigationStack` driven by a path pushes everything by value
  (`NavigationLink(value:)` + `navigationDestination(for:)`). One view-based
  link beneath a path-driven push reorders the stack.
- Launch work that touches the network runs as an `async let` beside the launch
  sequence and is awaited only where its result is needed; a slow fetch never
  delays a sheet or the first frame.

## Localization Readiness

Every user-facing string must be localizable from day one, even in a
single-language release:

- SwiftUI `Text`, `Label`, `Button` with **string literals** are automatically
  localization keys — keep them literals, don't pre-build them as `String`.
- User-facing strings created outside view builders use `String(localized:)`.
- Never concatenate sentence fragments or hand-roll plurals
  (`"word" + (n == 1 ? "" : "s")`). Interpolate whole sentences; use automatic
  grammar agreement (`^[\(n) words](inflect: true)`) or plural variations in the
  string catalog. The inflect directive is processed by `Text` and
  `AttributedString(localized:)` only — plain `String(localized:)` renders the
  raw markup on screen. For a plain `String`, go through
  `String(AttributedString(localized: ...).characters)`.
- Maintain a `Localizable.xcstrings` string catalog per user-facing target.
  Only a build inside the Xcode IDE regenerates it, and only for the
  `#if os(...)` branches the run destination compiles; command-line
  `xcodebuild` never rewrites it. After adding user-facing strings, build once
  in Xcode (per platform when strings are platform-gated) and commit the
  catalog diff.
- Content that ships as data (datasets, server responses) is localized as data,
  not through the string catalog — keep the two channels separate.

## Persisted State

- Keys and identifiers in persisted user state are permanent. Never derive an
  id from sort position or array index: one inserted record silently remaps
  every user's saved state onto different records across every synced device.
  Generated datasets keep a committed id ledger so regeneration preserves ids.
- Gating a previously free feature grants it to existing installs through a
  marker keyed on a flag the old version already set (a seen-welcome flag),
  recorded once per device and synced with the rest of the user's state.
- Device-local caches (fetched feeds, introduction markers, warm-up state) stay
  out of sync snapshots; synced state is the user's progress and preferences.

## Xcode Toolchain

- Relative file references in a hand-edited `.xcscheme` (a StoreKit
  configuration, for instance) resolve from the repository root, not the
  scheme's directory, and Xcode re-reads schemes only when the project is
  reopened.
- Entitlement changes need a build in the Xcode IDE per platform to refresh
  provisioning profiles; command-line builds cannot.
- Previews follow the scheme's run destination, so an iPhone destination never
  verifies macOS. macOS grouped forms ignore `listRowBackground`; row chrome
  needs its own macOS check.

## Access Control

- `private` by default for implementation details; internal only for what the
  module genuinely shares. Mark stored properties `private(set)` when outsiders
  may read but not write.

## Testing

- XCTest with behavior-describing names (`testResolveRegeneratesWhenPreferencesChange`).
- Inject isolation: throwaway `UserDefaults` suites, seeded random generators,
  fixed dates. Tests never touch real shared state (App Groups, keychain).
- Async tests use `async` test methods, not expectations, where possible.
