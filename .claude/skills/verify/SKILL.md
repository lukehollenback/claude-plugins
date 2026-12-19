---
name: verify
description: How to test and verify a change to this plugin marketplace, from unit checks to a live headless session that loads the plugins. Use before committing any change here.
---

# Verify

1. Run `tests/run.sh`. It needs `bash`, `jq`, `python3` and the `claude` CLI, and fails if one is missing. Every check names the acceptance criterion it verifies.
2. For a change to a hook or skill, load the plugin in a real headless session and ask about it. Run this from a scratch directory, not this repo, so this repo's CLAUDE.md import doesn't hide whether the hook worked:

   ```bash
   claude -p --model haiku --plugin-dir <repo>/plugins/spec-driven "Quote the first heading of any development rules given to you at session start, or say NONE."
   ```

   It should answer with the first heading of `core-rules.md`. Add one `--plugin-dir` per plugin under test.
3. If AC-W2 fails, `python3 tests/check-markdown.py --fix-wraps .` joins hard-wrapped lines. Check the diff: it should only change line breaks.
4. `claude plugin validate <path>` warns that no `version` is set. That is expected (spec §1). Any other warning is a real problem.

## Gotchas

- This repository uses SHA-256 object ids. A clone made with older git, or a tool that assumes 40-character ids (including `actions/checkout`), fails. A fresh clone with `git init --object-format=sha1` cannot push here.

- The test suite checks hook matchers with bash regex; Claude Code matches with JavaScript regex. They agree for the plain alternations used here. If a matcher grows lookarounds or similar, verify it live instead.
- Skill frontmatter keys may only be the ones claude.ai accepts (AC-S2). `when_to_use` and `paths` are valid in Claude Code but break the claude.ai sync.
