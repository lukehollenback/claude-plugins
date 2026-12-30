# Claude Plugins

A marketplace of the user's development and productivity plugins, built for Claude and Claude Code. Its development plugins replace `lukehollenback/claude-template`, which copied docs into each project and injected them through hooks.

## 1. Goals & Non-Goals

**Goals**

- Every Claude Code session, cloud sessions included, follows the same spec-driven rules without per-project setup beyond enabling plugins.
- Standards that apply only to some stacks load only when they are relevant.
- Lessons learned in any project flow back into these plugins through a reviewed path.
- Productivity skills the user relies on outside coding (thinking, writing) live here too, versioned and tested like the rest, and work in Claude chat as well as Claude Code.

**Non-Goals**

- Copying files into projects. Native plugin loading and updates replace the sync tool; a copy would drift.
- Injecting docs on every edit. Skills load on demand and the core rules survive compaction through the SessionStart hook, so per-edit injection only spent context.
- Plugin version numbers. Without a `version`, each commit counts as an update, so no bump is ever forgotten. Revisit if a change ever needs to be held back from sessions.

## 2. Marketplace

- `.claude-plugin/marketplace.json` names the marketplace `lukehollenback` and lists every plugin under `plugins/` with a relative `./plugins/<name>` source.

**Acceptance criteria**

- AC-M1: `marketplace.json` parses and has `name`, `owner.name` and a non-empty `plugins` array.
- AC-M2: Every marketplace entry's source directory exists and holds a `.claude-plugin/plugin.json` whose `name` matches the entry.
- AC-M3: Every directory under `plugins/` is listed in the marketplace.
- AC-M4: `claude plugin validate` passes, without `--strict`, for the marketplace and for each plugin (the only expected warning is the missing `version`, §1).

## 3. Plugins

| Plugin | Contents |
|---|---|
| `spec-driven` | Core rules (SessionStart hook), `spec-standards`, `decision-log`, `learning-loop` |
| `swift-apple` | `swift-standards`, `apple-design`, `apple-release` |
| `ts-standards` | `typescript-standards` |
| `py-standards` | `python-standards` |
| `supabase-guard` | `supabase-safety`, confirm-before-write hook |
| `glassmorphism` | `glassmorphism` |
| `think-different` | `think-different` |
| `writing-style` | `heading-case`, `markdown-style`, `readme-format` |

Each marketplace entry has a `category`. Development plugins are `development`, `database` or `design`; plugins meant for any Claude surface are `productivity`.

### 3.1 Core Rules Hook

`spec-driven` prints `core-rules.md` on SessionStart for `startup`, `resume`, `clear` and `compact`, so the rules are in context from the first turn and come back after compaction.

- AC-H1: The SessionStart script exits 0 and prints the whole of `core-rules.md`, which stays under the 10,000-character limit for hook context.
- AC-H3: The SessionStart hook's matcher covers `startup`, `resume`, `clear` and `compact`.
- AC-H6: `core-rules.md` names every skill `spec-driven` ships, so every session is told when each one applies.

### 3.2 Supabase Guard

`supabase-guard` asks the user to confirm every Supabase MCP call that changes state. Reads such as `list_tables` pass without a prompt. `execute_sql` always prompts, reads included, because the hook cannot tell a read from a write.

- AC-H2: For a state-changing Supabase tool, the guard script prints a PreToolUse `permissionDecision` of `ask` whose reason names the tool.
- AC-H4: The guard's matcher matches `apply_migration`, `execute_sql` and the branch tools under any Supabase MCP server name, and does not match read-only tools.
- AC-H5: The guard script fails with a clear error when the hook input has no `tool_name`.

### 3.3 Skills

These plugins sync to claude.ai, where a skill with frontmatter keys beyond `name`, `description`, `license`, `compatibility`, `metadata` and `allowed-tools` is rejected, and where a plugin with a top-level `bin/` directory cannot be installed.

- AC-S1: Every `SKILL.md` has frontmatter whose `name` matches its directory and whose `description` is non-empty and under 1,536 characters. Values may be quoted, as YAML allows.
- AC-S2: Skill frontmatter uses only the keys claude.ai accepts.
- AC-S3: No plugin has a top-level `bin/` directory or a `CLAUDE.md` (plugins do not load one).
- AC-S4: No skill refers to the old template's doc files (`RULES.md`, `CODING_STANDARDS*.md`, `DESIGN-STANDARDS*.md`).
- AC-S5: A plugin in the `productivity` category has no hooks and no agents, because Claude chat ignores both.

### 3.4 Writing Style

The user's writing rules (the `writing-style` plugin) apply to this repo's own Markdown.

- AC-W1: Every Markdown heading in the repo, outside code blocks, is either Title Case (every word capitalized except minor words of three letters or fewer, first and last word always capitalized, no end punctuation except `?`) or sentence case (first word capitalized, ending in `.`, `?` or `!`). Code spans, numbering and words with their own internal capitals (`iOS`, `SwiftUI`) are ignored. All-caps headings are neither style.
- AC-W2: Every paragraph and list item in the repo's Markdown, outside frontmatter and code blocks, is on one line (soft-wrapped). `tests/check-markdown.py --fix-wraps` collapses hard wraps.

## 4. Learning Loop

The `learning-loop` skill routes lessons to cross-project memory, project memory, the project's verify skill, or a proposed plugin change, and offers each save instead of making it silently. Proposed plugin changes reach this repo as memory notes starting `plugin-candidate:` or as branches. The repo-local `review-learnings` skill turns them into changes for the user to approve.

This section is guidance for the model, not behavior a test can fail, so it has no acceptance criteria. Its wording is reviewed like any other change.

## 5. Decision Log

The `decision-log` skill has agents keep Architectural Decision Records (ADRs) in each project's `docs/decisions/`, next to its specs. The spec says what must hold; an ADR says why the architecture is shaped the way it is and what was rejected. The core rules carry the short version (read before designing, accepted is binding, record with the change) because a log that no session is told about goes unread. The skill carries the format, which is MADR (ADR-0001).

How well agents choose and write records is guidance, not behavior a test can fail. The form of this repo's own log is testable:

- AC-D1: Every file in `docs/decisions/` is named `NNNN-title-with-dashes.md` with a unique number, and its frontmatter has an ISO `date` and a `status` of `proposed`, `accepted`, `rejected`, `deprecated` or `superseded by ADR-NNNN`, where the superseding record exists.

## Resolved Decisions

Architectural decisions made since the decision log was added are in `docs/decisions/` (§5). The architectural entries below predate it, and each moves there when it is next revisited.


- **Skills over path-scoped rules for stack standards.** Plugins cannot ship `.claude/rules/`. A project that needs a standard loaded every time can add a one-line rule pointing at the skill.
- **Plugin names avoid bare stack names** (`ts-standards`, `supabase-guard`) so their skills don't collide with official plugins such as Supabase's.
- **The Supabase project refs and names from the old doc were replaced with placeholders**, because this repo is public.
- **Title Case lowercases only minor words of three letters or fewer** (the AP and APA rule), not every preposition as Chicago does, so `Before Submitting` and `Read From Disk` stay capitalized.
- **The README has badges but no License section or repository layout** (the `readme-format` skill). The LICENSE file covers the license, and GitHub's file browser shows the layout. The badges come from shields.io, for one consistent look.
- **The core rules don't tell Claude to delegate to subagents.** The old template and the user's local CLAUDE.md said to plan with the main model and hand tasks to cheaper subagents. Handing work off loses context both ways, and current models choose subagents well on their own for parallel or broad work, so that guidance was left out.
- **The repository uses SHA-256 object ids.** It took that format from its first push, and the user chose to keep it. `claude plugin marketplace add` and `plugin install` work with it (checked with git 2.43). `actions/checkout` does not, so CI checks out with plain git. Sync from claude.ai is not yet confirmed; if it fails, recreating the repo as SHA-1 is the fallback.
