#!/usr/bin/env bash
#
# SessionStart hook: prints the core rules so they are in context at startup and again
# after /clear or compaction. Plugins cannot ship a CLAUDE.md, so this is the supported
# way to make instructions always-on (spec §3.1, AC-H1).

set -euo pipefail

RULES="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}/core-rules.md"

if [[ ! -f "$RULES" ]]; then
  echo "spec-driven plugin: core rules not found at $RULES." >&2
  exit 1
fi

cat "$RULES"
