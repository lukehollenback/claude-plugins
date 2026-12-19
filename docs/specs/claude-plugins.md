# claude-plugins

A Claude Code plugin marketplace holding the user's development standards. It replaces
`lukehollenback/claude-template`, which copied docs into each project and injected them
through hooks.

## 1. Goals & Non-Goals

**Goals**

- Every Claude Code session, cloud sessions included, follows the same spec-driven rules
  without per-project setup beyond enabling plugins.
- Standards that apply only to some stacks load only when they are relevant.
- Lessons learned in any project flow back into these plugins through a reviewed path.

**Non-Goals**

- Copying files into projects. Native plugin loading and updates replace the sync tool;
  a copy would drift.
- Injecting docs on every edit. Skills load on demand and the core rules survive
  compaction through the SessionStart hook, so per-edit injection only spent context.
- Plugin version numbers. Without a `version`, each commit counts as an update, so no
  bump is ever forgotten. Revisit if a change ever needs to be held back from sessions.

## 2. Marketplace

- `.claude-plugin/marketplace.json` names the marketplace `lukehollenback` and lists
  every plugin under `plugins/` with a relative `./plugins/<name>` source.

**Acceptance criteria**

- AC-M1: `marketplace.json` parses and has `name`, `owner.name` and a non-empty
  `plugins` array.
- AC-M2: Every marketplace entry's source directory exists and holds a
  `.claude-plugin/plugin.json` whose `name` matches the entry.
- AC-M3: Every directory under `plugins/` is listed in the marketplace.
- AC-M4: `claude plugin validate` passes, without `--strict`, for the marketplace and
  for each plugin (the only expected warning is the missing `version`, §1).

## 3. Plugins

| Plugin | Contents |
|---|---|
| `spec-driven` | Core rules (SessionStart hook), `spec-standards`, `learning-loop` |
| `swift-apple` | `swift-standards`, `apple-design`, `apple-release` |
| `ts-standards` | `typescript-standards` |
| `supabase-guard` | `supabase-safety`, confirm-before-write hook |
| `glassmorphism` | `glassmorphism` |

### 3.1 Core rules hook

`spec-driven` prints `core-rules.md` on SessionStart for `startup`, `resume`, `clear`
and `compact`, so the rules are in context from the first turn and come back after
compaction.

- AC-H1: The SessionStart script exits 0 and prints the whole of `core-rules.md`, which
  stays under the 10,000-character limit for hook context.
- AC-H3: The SessionStart hook's matcher covers `startup`, `resume`, `clear` and
  `compact`.

### 3.2 Supabase guard

`supabase-guard` asks the user to confirm every Supabase MCP call that changes state.
Reads such as `list_tables` pass without a prompt. `execute_sql` always prompts, reads
included, because the hook cannot tell a read from a write.

- AC-H2: For a state-changing Supabase tool, the guard script prints a PreToolUse
  `permissionDecision` of `ask` whose reason names the tool.
- AC-H4: The guard's matcher matches `apply_migration`, `execute_sql` and the branch
  tools under any Supabase MCP server name, and does not match read-only tools.
- AC-H5: The guard script fails with a clear error when the hook input has no
  `tool_name`.

### 3.3 Skills

These plugins sync to claude.ai, where a skill with frontmatter keys beyond `name`,
`description`, `license`, `compatibility`, `metadata` and `allowed-tools` is rejected,
and where a plugin with a top-level `bin/` directory cannot be installed.

- AC-S1: Every `SKILL.md` has frontmatter whose `name` matches its directory and whose
  `description` is non-empty and under 1,536 characters.
- AC-S2: Skill frontmatter uses only the keys claude.ai accepts.
- AC-S3: No plugin has a top-level `bin/` directory or a `CLAUDE.md` (plugins do not load
  one).
- AC-S4: No skill refers to the old template's doc files (`RULES.md`,
  `CODING_STANDARDS*.md`, `DESIGN-STANDARDS*.md`).

## 4. Learning loop

The `learning-loop` skill routes lessons to cross-project memory, project memory, the
project's verify skill, or a proposed plugin change, and offers each save instead of
making it silently. Proposed plugin changes reach this repo as memory notes starting
`plugin-candidate:` or as branches. The repo-local `review-learnings` skill turns them
into changes for the user to approve.

This section is guidance for the model, not behavior a test can fail, so it has no
acceptance criteria. Its wording is reviewed like any other change.

## Resolved Decisions

- **Skills over path-scoped rules for stack standards.** Plugins cannot ship
  `.claude/rules/`. A project that needs a standard loaded every time can add a one-line
  rule pointing at the skill.
- **Plugin names avoid bare stack names** (`ts-standards`, `supabase-guard`) so their
  skills don't collide with official plugins such as Supabase's.
- **The Supabase project refs and names from the old doc were replaced with
  placeholders**, because this repo is public.
- **The repository uses SHA-256 object ids.** It took that format from its first push,
  and the user chose to keep it. `claude plugin marketplace add` and `plugin install`
  work with it (checked with git 2.43). `actions/checkout` does not, so CI checks out
  with plain git. Sync from claude.ai is not yet confirmed; if it fails, recreating the
  repo as SHA-1 is the fallback.
