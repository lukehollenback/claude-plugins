#!/usr/bin/env bash
#
# Test suite for the marketplace (docs/specs/claude-plugins.md). Each check names the
# acceptance criterion it verifies. Requires bash, jq, python3 and the claude CLI.

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

for tool in jq python3 claude; do
  command -v "$tool" >/dev/null || { echo "Missing required tool: $tool." >&2; exit 2; }
done

PASS=0
FAIL=0
pass() { PASS=$((PASS + 1)); echo "ok   $1"; }
fail() { FAIL=$((FAIL + 1)); echo "FAIL $1"; [[ -n "${2:-}" ]] && echo "     $2"; }

MARKET=.claude-plugin/marketplace.json

# AC-M1
if jq -e '(.name | type == "string") and (.owner.name | type == "string") and (.plugins | length > 0)' "$MARKET" >/dev/null 2>&1; then
  pass "AC-M1 marketplace.json has name, owner.name and plugins"
else
  fail "AC-M1 marketplace.json has name, owner.name and plugins"
fi

# AC-M2
m2_ok=true
while IFS=$'\t' read -r name source; do
  manifest="$source/.claude-plugin/plugin.json"
  if [[ ! -f "$manifest" ]]; then
    m2_ok=false; fail "AC-M2 $name has a plugin.json" "missing $manifest"
  elif [[ "$(jq -r .name "$manifest")" != "$name" ]]; then
    m2_ok=false; fail "AC-M2 $name plugin.json name matches" "found $(jq -r .name "$manifest")"
  fi
done < <(jq -r '.plugins[] | [.name, .source] | @tsv' "$MARKET")
$m2_ok && pass "AC-M2 every marketplace entry has a matching plugin.json"

# AC-M3
m3_ok=true
for dir in plugins/*/; do
  name="$(basename "$dir")"
  jq -e --arg n "$name" '.plugins | any(.name == $n)' "$MARKET" >/dev/null \
    || { m3_ok=false; fail "AC-M3 $name is listed in the marketplace"; }
done
$m3_ok && pass "AC-M3 every plugin directory is listed"

# AC-M4
m4_ok=true
for target in . plugins/*; do
  out="$(claude plugin validate "$target" 2>&1)" || { m4_ok=false; fail "AC-M4 claude plugin validate $target" "$(echo "$out" | grep -E '✘|×' | head -3)"; }
done
$m4_ok && pass "AC-M4 claude plugin validate passes for the marketplace and each plugin"

# AC-H1
rules="plugins/spec-driven/core-rules.md"
out="$(CLAUDE_PLUGIN_ROOT="$ROOT/plugins/spec-driven" plugins/spec-driven/scripts/session-start.sh)"
status=$?
if [[ $status -eq 0 && "$out" == "$(cat "$rules")" && ${#out} -lt 10000 ]]; then
  pass "AC-H1 SessionStart prints the core rules (${#out} chars)"
else
  fail "AC-H1 SessionStart prints the core rules" "exit $status, ${#out} chars"
fi

# AC-H3
matcher="$(jq -r '.hooks.SessionStart[0].matcher' plugins/spec-driven/hooks/hooks.json)"
h3_ok=true
for source in startup resume clear compact; do
  [[ "$source" =~ ^($matcher)$ ]] || { h3_ok=false; fail "AC-H3 SessionStart matcher covers $source"; }
done
$h3_ok && pass "AC-H3 SessionStart matcher covers startup, resume, clear and compact"

# AC-H6
h6_ok=true
for dir in plugins/spec-driven/skills/*/; do
  name="$(basename "$dir")"
  grep -qF "\`$name\`" "$rules" || { h6_ok=false; fail "AC-H6 core rules name the $name skill"; }
done
$h6_ok && pass "AC-H6 core rules name every spec-driven skill"

# AC-H2
guard="plugins/supabase-guard/scripts/confirm-write.sh"
out="$(echo '{"hook_event_name":"PreToolUse","tool_name":"mcp__plugin_supabase_supabase__apply_migration","tool_input":{}}' | "$guard")"
if echo "$out" | jq -e '.hookSpecificOutput.hookEventName == "PreToolUse" and .hookSpecificOutput.permissionDecision == "ask" and (.hookSpecificOutput.permissionDecisionReason | contains("apply_migration"))' >/dev/null 2>&1; then
  pass "AC-H2 guard asks for confirmation and names the tool"
else
  fail "AC-H2 guard asks for confirmation and names the tool" "$out"
fi

# AC-H4
gmatcher="$(jq -r '.hooks.PreToolUse[0].matcher' plugins/supabase-guard/hooks/hooks.json)"
h4_ok=true
for tool in mcp__plugin_supabase_supabase__apply_migration mcp__Supabase__execute_sql mcp__supabase__delete_branch mcp__supabase__merge_branch; do
  [[ "$tool" =~ ^($gmatcher)$ ]] || { h4_ok=false; fail "AC-H4 guard matches $tool"; }
done
for tool in mcp__supabase__list_tables mcp__supabase__list_branches mcp__supabase__generate_typescript_types Edit; do
  [[ "$tool" =~ ^($gmatcher)$ ]] && { h4_ok=false; fail "AC-H4 guard ignores $tool"; }
done
$h4_ok && pass "AC-H4 guard matches state-changing Supabase tools only"

# AC-H5
if err="$(echo '{"hook_event_name":"PreToolUse"}' | "$guard" 2>&1)"; then
  fail "AC-H5 guard fails without tool_name" "exited 0"
elif [[ "$err" == *"no tool_name"* ]]; then
  pass "AC-H5 guard fails clearly without tool_name"
else
  fail "AC-H5 guard fails clearly without tool_name" "$err"
fi

# AC-S1, AC-S2
skill_report="$(python3 - <<'PY'
import pathlib, re
allowed = {"name", "description", "license", "compatibility", "metadata", "allowed-tools"}
for path in sorted(pathlib.Path("plugins").glob("*/skills/*/SKILL.md")):
    text = path.read_text()
    m = re.match(r"---\n(.*?)\n---\n", text, re.S)
    if not m:
        print(f"S1\t{path}: no frontmatter"); continue
    fields = dict(line.split(":", 1) for line in m.group(1).splitlines() if re.match(r"^[A-Za-z_-]+:", line))
    fields = {k.strip(): v.strip().strip(chr(34) + chr(39)) for k, v in fields.items()}
    if fields.get("name") != path.parent.name:
        print(f"S1\t{path}: name {fields.get('name')!r} != {path.parent.name!r}")
    desc = fields.get("description", "")
    if not desc or len(desc) >= 1536:
        print(f"S1\t{path}: description empty or too long ({len(desc)})")
    extra = set(fields) - allowed
    if extra:
        print(f"S2\t{path}: keys not accepted on claude.ai: {sorted(extra)}")
PY
)" || skill_report="S1	skill checker crashed (exit $?)
S2	skill checker crashed"
grep -q '^S1' <<<"$skill_report" && fail "AC-S1 skill frontmatter" "$(grep '^S1' <<<"$skill_report")" || pass "AC-S1 every skill has a matching name and a description"
grep -q '^S2' <<<"$skill_report" && fail "AC-S2 skill frontmatter keys" "$(grep '^S2' <<<"$skill_report")" || pass "AC-S2 skills use only keys claude.ai accepts"

# AC-S3
bad="$(ls -d plugins/*/bin plugins/*/CLAUDE.md 2>/dev/null || true)"
[[ -z "$bad" ]] && pass "AC-S3 no plugin has bin/ or CLAUDE.md" || fail "AC-S3 no plugin has bin/ or CLAUDE.md" "$bad"

# AC-S4
stale="$(grep -rlE 'RULES\.md|CODING_STANDARDS[^ ]*\.md|DESIGN-STANDARDS[^ ]*\.md' plugins || true)"
[[ -z "$stale" ]] && pass "AC-S4 no skill refers to the old template docs" || fail "AC-S4 no skill refers to the old template docs" "$stale"

# AC-S5
s5_bad=""
while IFS= read -r name; do
  for part in hooks agents; do
    [[ -e "plugins/$name/$part" ]] && s5_bad+="plugins/$name/$part "
  done
  jq -e '.hooks or .agents' "plugins/$name/.claude-plugin/plugin.json" >/dev/null 2>&1 && s5_bad+="plugins/$name/.claude-plugin/plugin.json "
done < <(jq -r '.plugins[] | select(.category == "productivity") | .name' "$MARKET")
[[ -z "$s5_bad" ]] && pass "AC-S5 productivity plugins have no hooks or agents" || fail "AC-S5 productivity plugins have no hooks or agents" "$s5_bad"

# AC-D1
adr_report="$(python3 - 2>&1 <<'PY'
import pathlib, re
files = sorted(pathlib.Path("docs/decisions").iterdir())
if not files:
    print("docs/decisions is empty")
numbers = [p.name[:4] for p in files]
for path in files:
    if not re.fullmatch(r"\d{4}(-[a-z0-9]+)+\.md", path.name):
        print(f"{path}: not named NNNN-title-with-dashes.md"); continue
    if numbers.count(path.name[:4]) > 1:
        print(f"{path}: number is used more than once")
    m = re.match(r"---\n(.*?)\n---\n", path.read_text(), re.S)
    fields = dict(re.findall(r"^(\w+): *(.*?) *$", m.group(1), re.M)) if m else {}
    if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", fields.get("date", "")):
        print(f"{path}: no ISO date")
    status = fields.get("status", "")
    successor = re.fullmatch(r"superseded by ADR-(\d{4})", status)
    if successor and successor.group(1) not in numbers:
        print(f"{path}: superseding ADR-{successor.group(1)} does not exist")
    elif not successor and status not in {"proposed", "accepted", "rejected", "deprecated"}:
        print(f"{path}: invalid status {status!r}")
PY
)" || adr_report="decision record checker crashed: $adr_report"
[[ -z "$adr_report" ]] && pass "AC-D1 decision records are well named, dated and have a valid status" || fail "AC-D1 decision records" "$adr_report"

# AC-W1, AC-W2
md_report="$(python3 "$ROOT/tests/check-markdown.py" "$ROOT" 2>&1)" || md_report="markdown checker crashed: $md_report"
w2="$(grep -E 'hard-wrapped|crashed' <<<"$md_report" || true)"
w1="$(grep -v 'hard-wrapped' <<<"$md_report" || true)"
[[ -z "$w1" ]] && pass "AC-W1 headings are Title Case or punctuated sentence case" || fail "AC-W1 headings are Title Case or punctuated sentence case" "$w1"
[[ -z "$w2" ]] && pass "AC-W2 paragraphs and list items are soft-wrapped" || fail "AC-W2 paragraphs and list items are soft-wrapped" "$w2"

echo
echo "$PASS passed, $FAIL failed."
[[ $FAIL -eq 0 ]]
