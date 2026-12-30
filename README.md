<div align="center">
  <img src="assets/icon.svg" alt="Claude Plugins logo" width="64" height="64">
  <h1>Claude Plugins<br><sub>Development &amp; Productivity Marketplace</sub></h1>
  <a href="https://github.com/lukehollenback/claude-plugins/actions/workflows/tests.yml"><img src="https://img.shields.io/github/actions/workflow/status/lukehollenback/claude-plugins/tests.yml?label=tests" alt="Tests"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/lukehollenback/claude-plugins" alt="License"></a>
</div>

A marketplace of development and productivity plugins built for Claude and Claude Code: spec-driven development with tests, standards for the stacks I build on, and skills for thinking and writing. Plugins are plain skills and hooks, synced to every Claude surface from [claude.ai/customize/plugins](https://claude.ai/customize/plugins).

## Plugins

| Plugin | Category | What It Does |
|---|---|---|
| `spec-driven` | Development | Puts the core rules (spec → tests → code → commit, tests are sacred, fail fast) in context at session start and after compaction. Skills: `spec-standards` for the spec format, `decision-log` for architectural decision records in `docs/decisions/`, `learning-loop` for routing lessons into memory or back into these plugins. |
| `swift-apple` | Development | Skills: `swift-standards`, `apple-design` (Human Interface Guidelines), `apple-release` (App Store release ritual). |
| `ts-standards` | Development | Skill: `typescript-standards`. |
| `py-standards` | Development | Skill: `python-standards` (uv for Python, environments, dependencies and scripts). |
| `supabase-guard` | Development | Skill: `supabase-safety`. Hook: every Supabase MCP call that changes state asks for confirmation first. |
| `glassmorphism` | Development | Skill: `glassmorphism` design system tokens and rules. |
| `think-different` | Productivity | Skill: for non-routine asks, finds a flanking approach that beats the default answer. |
| `writing-style` | Productivity | Skills: `heading-case` (Title Case or punctuated sentence case, nothing between), `markdown-style` (soft wraps, arrows), and `readme-format`. |

Skills load only when they're relevant, so an enabled plugin you aren't using costs one line of context per skill. Productivity plugins are skills only, because Claude chat ignores hooks and agents.

## Install

On claude.ai, add this repository as a marketplace at [claude.ai/customize/plugins](https://claude.ai/customize/plugins) and turn on the plugins you want. They sync into chat, Cowork, and Claude Code sessions in the cloud and in the terminal.

> [!WARNING]
> As of 2026-12-19, adding the marketplace from Claude Desktop does not seem to actually make the plugins available for cloud sessions or on other computers. It seems to just install them locally. So, make sure to add this marketplace from [claude.ai/customize/plugins](https://claude.ai/customize/plugins) in your browser, even if you mainly work out of Claude Desktop.

From the Claude Code CLI alone:

```
/plugin marketplace add lukehollenback/claude-plugins
```

```
/plugin install spec-driven@lukehollenback
```

Plugins have no version numbers, so every commit counts as an update. Turn on auto-update for this marketplace in `/plugin` → Marketplaces, or run `/plugin marketplace update lukehollenback`.

## How Lessons Get Back In

The `learning-loop` skill offers to save lessons as you work: preferences to cross-project memory, project gotchas to project memory, build steps to the project's `verify` skill. A lesson that belongs in a plugin is saved as a memory note starting `plugin-candidate:`, or filed as an issue labeled `learning`. In a session on this repo, the `review-learnings` skill collects the candidates and proposes changes for approval.

## Development

The spec is [`docs/specs/claude-plugins.md`](docs/specs/claude-plugins.md). Architectural decisions are in [`docs/decisions/`](docs/decisions/). Run the tests with `tests/run.sh` (needs `jq`, `python3` and the `claude` CLI); CI runs them on every push.

The repository uses SHA-256 object ids, so clone it with a recent git, and expect tools that assume 40-character commit ids (such as `actions/checkout`) to fail.
