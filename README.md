# claude-plugins

[![Tests](https://github.com/lukehollenback/claude-plugins/actions/workflows/tests.yml/badge.svg)](https://github.com/lukehollenback/claude-plugins/actions/workflows/tests.yml)

A Claude Code plugin marketplace for spec-driven development with tests, plus standards
for the stacks I build on. It replaces
[claude-template](https://github.com/lukehollenback/claude-template), which copied docs
into each project and injected them through hooks.

## Plugins

| Plugin | What it does |
|---|---|
| `spec-driven` | Puts the core rules (spec → tests → code → commit, tests are sacred, fail fast) in context at session start and after compaction. Skills: `spec-standards` for the spec format, `learning-loop` for routing lessons into memory or back into these plugins. Install everywhere. |
| `swift-apple` | Skills: `swift-standards`, `apple-design` (Human Interface Guidelines), `apple-release` (App Store release ritual). |
| `ts-standards` | Skill: `typescript-standards`. |
| `supabase-guard` | Skill: `supabase-safety`. Hook: every Supabase MCP call that changes state asks for confirmation first. |
| `glassmorphism` | Skill: `glassmorphism` design system tokens and rules. |

Stack skills load only when they're relevant, so enabling a plugin you don't use in a
given project costs one line of context per skill.

## Install

**Claude Code on the web and every other surface:** add this repository as a
marketplace at [claude.ai/customize/plugins](https://claude.ai/customize/plugins) and
turn on the plugins you want. Plugins enabled there sync into cloud and terminal
sessions.

**Claude Code CLI only:**

```
/plugin marketplace add lukehollenback/claude-plugins
/plugin install spec-driven@lukehollenback
```

Plugins have no `version`, so every commit counts as an update. Turn on auto-update for
this marketplace in `/plugin` → Marketplaces, or run `/plugin marketplace update
lukehollenback`.

## How lessons get back in here

The `learning-loop` skill offers to save lessons as you work: preferences to
cross-project memory, project gotchas to project memory, build steps to the project's
`verify` skill. When a lesson belongs in a plugin, it's saved as a memory note starting
`plugin-candidate:` (or filed as an issue labeled `learning`). In a session on this repo,
the `review-learnings` skill collects the candidates and proposes changes for approval.

## Development

The spec is [`docs/specs/claude-plugins.md`](docs/specs/claude-plugins.md). Run the
tests with `tests/run.sh` (needs `jq`, `python3` and the `claude` CLI).

## License

Apache 2.0.
