---
name: apple-release
description: How an App Store release is cut, tagged and described: version trains, tags, in-app release notes, store copy, pre-submission checks. Use before bumping a version, tagging a release, writing release notes, or submitting to App Store review.
---

# Release Standards — Apple Platforms

The release ritual for apps shipped through App Store Connect, with builds produced by
Xcode Cloud (or an archive) from a pushed commit. Code-level rules →
the `swift-standards` skill; design rules → the `apple-design` skill.

---

## Version Trains

- `MARKETING_VERSION` names the train. The build number belongs to the build system and
  is left alone in the project file.
- A train opens with a single commit that bumps the marketing version and nothing else
  ("Open the 1.6 release train."), made the moment the previous version is submitted.
- Work on the next version never waits for review: the submitted build is identified by
  its tag, not by the tip of `main`.

## Tagging

- When a build goes to review, tag the commit it was built from → the commit that was
  pushed, which may sit behind local `main` → as an annotated `vX.Y` tag whose message
  summarizes the release in one paragraph. Push the tag with the branch.
- Never move or recreate a tag. A rejected build that needs code changes ships as a new
  build from a later commit; the tag stays on what was actually submitted.

## Release Notes

- The app carries its own release notes (a what's-new sheet and, where offered, an update
  notification) keyed by marketing version, so a once-per-release stamp never re-fires
  across TestFlight builds. The notes change to the new version when the new version has
  something to say, not when the train opens.
- Store "What's New" copy is plain text → App Store Connect renders no markdown. One
  bullet per user-visible change, feature name then one sentence, with in-app wording and
  store wording in agreement. A pricing or access change (a feature joining a paid tier)
  says what existing users keep.
- Metadata that names a screen or setting is checked against the submitted build, not the
  working tree.

## Before Submitting

- A clean build in the Xcode IDE on each platform, so string catalogs are regenerated and
  committed (command-line builds never rewrite them) and provisioning is current.
- The full test suite and the app scheme build green on the commit being tagged.
- Every screen touched this release verified on iPhone, a regular-width device (iPad or an
  open foldable), and macOS where the app ships there → light and dark.
- Screenshot sets and any composite marketing image live under `assets/screenshots/`,
  versioned beside the sources they were cut from.
