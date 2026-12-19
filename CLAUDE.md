# Claude Plugins

A marketplace of the user's development and productivity plugins for Claude and Claude
Code. The spec is `docs/specs/claude-plugins.md`; read it before changing anything here.

The core rules apply to this repo too. They are imported here so they load even without
the plugin installed:

@plugins/spec-driven/core-rules.md

## Working in This Repo

- The verify skill (`.claude/skills/verify/SKILL.md`) says how to test a change.
- Lessons proposed from other projects are reviewed with the `review-learnings` skill.
- `core-rules.md` is printed into every session the user runs. Keep it short (it is
  about 2,000 characters; the hard limit is 10,000) and put detail in skills.
- This repo is public. Never put project refs, internal hostnames, customer or colleague
  names, or anything else project-private into a plugin. Use placeholders.
