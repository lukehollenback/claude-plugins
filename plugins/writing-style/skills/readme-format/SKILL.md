---
name: readme-format
description: How the user's repository READMEs are laid out: a centered header with the project icon, name, subtitle and badges, a one-paragraph intro, then sections that explain how the project works. Use when creating or rewriting a README, or adding a section to one.
---

# README Format

The model to follow is the README of [lukehollenback/claude-plugins](https://github.com/lukehollenback/claude-plugins), which uses this layout.

## Header

A centered block with the project's icon, its name with a short subtitle, and a row of badges:

```html
<div align="center">
  <img src="assets/icon.svg" alt="Project Name logo" width="64" height="64">
  <h1>Project Name<br><sub>Short Subtitle in Title Case</sub></h1>
  <a href="https://github.com/OWNER/REPO/actions/workflows/tests.yml"><img src="https://img.shields.io/github/actions/workflow/status/OWNER/REPO/tests.yml?label=tests" alt="Tests"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/OWNER/REPO" alt="License"></a>
</div>
```

- The icon is the project's own file, committed in the repo (the site favicon, the app icon, or `assets/icon.svg`). It's a square, 64 by 64 in the header. If the project has no icon, make a simple one in the same style: an SVG rounded square (`rx` about a fifth of the width) with a bold fill and a single stroked line glyph in a dark color. Never use another company's logo or trademark.
- The subtitle says what the project is in a few words. Escape `&` as `&amp;` inside the HTML.
- Badges sit on one line under the subtitle, each linking to what it reports. Include CI status for every workflow worth watching and the license, plus anything else live and useful (release version, platforms, deploy status). Use shields.io for a consistent look. Skip badges for a repo with no CI and no license.
- Nothing else goes in the header: no tagline paragraph.

## Intro

One plain paragraph straight after the header, with no heading of its own: what the project is, what it's built with, and where it lives (link the live URL or the install command's target if there is one).

## Sections

- Headings follow the `heading-case` skill. Top-level sections are short Title Case names that say what the section explains: `How It Fits Together`, `The Build`, `Hosting`, `Upkeep`.
- Explain how the project works, in the order a newcomer needs it: the big picture (often a plain-text diagram in a code block), the pieces (a table), then how to build, test, deploy and maintain it.
- **Tables** for anything with the same few attributes per item: services and plans, plugins and contents, fields and keys.
- **Bulleted lists of behaviors** lead with a bold sentence, then the detail: `- **Writes clean URLs.** Links point to ...`
- Commands go in fenced code blocks, one command per block when they're run one after another.

## Leave Out

- A License section. The LICENSE file in the repo already says it.
- A repository layout or file tree. GitHub's file browser already shows it, and one-line descriptions of each path rarely help. Name a notable directory or two in passing, only where a reader needs it.
- A table of contents and "Contributing" boilerplate, unless the user asks for them.
- Anything private if the repo is public: internal hostnames, project ids, colleagues' or customers' names.
