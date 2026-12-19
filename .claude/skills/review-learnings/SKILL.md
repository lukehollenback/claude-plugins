---
name: review-learnings
description: Review lessons proposed from other projects (memory notes starting plugin-candidate, and GitHub issues labeled learning) and turn the ones the user approves into plugin changes. Use when the user asks to review learnings or update the plugins from what was learned.
---

# Review Learnings

Lessons from other projects reach this repo as proposals. Nothing gets promoted without
the user's yes.

## 1. Gather the Candidates

- Memory: list notes with previews and read every note whose description or first line
  starts `plugin-candidate:`. If memory only shows this repo's own notes, say so plainly:
  the cross-project candidates are not reachable from this session, and the user can
  paste them in or file them as issues.
- GitHub: open issues in `lukehollenback/claude-plugins` labeled `learning`.

## 2. Judge Each One

For each candidate, read the plugin text it would change, then put it in one of these
groups:

- **Promote**: it recurs across projects or fixes a rule that allowed a real mistake.
- **Merge**: an existing line already says most of it, so sharpen that line instead of
  adding a new one.
- **Hold**: a single incident. Leave it in memory until it happens again.
- **Reject**: wrong, stale, or only true for one project. Say which, and suggest moving
  it to that project's memory.

Also check that it doesn't contradict another rule or skill. If it does, bring both to
the user.

## 3. Present, Then Change

- Show the user a short table: candidate, source, group, and the exact wording you'd
  add or change. Wait for their decision on each one.
- For each approved change: edit the skill or `core-rules.md`, update the spec if a
  behavior or acceptance criterion changes, run the verify skill, and commit with a
  message that says why and where the lesson came from.
- Keep `core-rules.md` short. A detail belongs in a skill; only a rule that applies to
  every session goes in the core rules.
- Afterwards, offer to update or remove the memory notes and close the issues that were
  handled. Only take out what the user agrees to.
