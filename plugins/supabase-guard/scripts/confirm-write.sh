#!/usr/bin/env bash
#
# PreToolUse hook for Supabase MCP tools that change state. It asks the user to confirm
# every such call, so "confirm the branch before any write" holds even when the model
# forgets the supabase-safety skill (spec §3.2, AC-H2). The matcher in hooks.json picks
# which tools reach this script; this script only builds the prompt.
#
# No dependencies beyond bash, grep and sed, so it runs on a stock macOS or Linux box.

set -euo pipefail

INPUT="$(cat)"
TOOL_NAME="$(printf '%s' "$INPUT" | grep -o '"tool_name"[[:space:]]*:[[:space:]]*"[^"]*"' | sed 's/.*"\([^"]*\)"$/\1/' || true)"

if [[ -z "$TOOL_NAME" ]]; then
  echo "supabase-guard: hook input had no tool_name." >&2
  exit 1
fi

REASON="Supabase change via ${TOOL_NAME##*__}. Confirm the target branch name and project_ref first: main is production."

printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"%s"}}\n' "$REASON"
