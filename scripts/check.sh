#!/usr/bin/env bash
# Checks the skill, the personas, the plugin manifests and a real install.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
TMP="$(mktemp -d)"
trap 'rm -rf "${TMP}"' EXIT

pass() { echo "[PASS] $1"; }
fail() { echo "[FAIL] $1" >&2; exit 1; }

SKILL=skills/konsey/SKILL.md
AGENTS=skills/konsey/agents
members=(karahanli lazziya husrev testere nizamettin samuel kilic)

# --- skill ---
grep -qx "name: konsey" "${SKILL}" || fail "skill name must be konsey"
for needle in "Voice Contract" "Anti-conformity directive" "Üye A" "CHAIRMAN" "Kill Criteria" "Concrete Next Step" \
  "schema_version: 1" "Tek ajan modu" "## Host notes" "**Claude Code.**" "**Codex.**" "**Antigravity.**"; do
  grep -qF "${needle}" "${SKILL}" || fail "SKILL.md lost: ${needle}"
done
[[ "$(wc -w < "${SKILL}")" -le 2000 ]] || fail "SKILL.md is over 2000 words; move detail to references/"
while read -r path; do
  [[ -e "skills/konsey/${path}" ]] || fail "SKILL.md mentions a missing file: ${path}"
done < <(grep -oE '(references|scripts)/[a-z-]+\.[a-z]+' "${SKILL}" skills/konsey/references/*.md -h | sort -u)
pass "SKILL.md is complete and compact"

if git grep -nE 'Socrates|Torvalds|SKILL\.(claude|codex|antigravity)|gpt-[0-9]|gemini-[0-9]' -- skills README.md AGENTS.md; then
  fail "leftover upstream names, removed files or pinned models (see above)"
fi
pass "No leftovers and no pinned models"

# --- personas ---
sections=("IDENTITY" "GROUNDING PROTOCOL" "WHAT YOU SEE AND WHAT YOU MISS" "RELATIONS WITH THE COUNCIL" "ANALYTICAL METHOD" "OUTPUT FORMAT (WHEN DELIBERATING)")
[[ "$(find "${AGENTS}" -name 'konsey-*.md' | wc -l)" -eq "${#members[@]}" ]] || fail "expected ${#members[@]} personas"
for member in "${members[@]}"; do
  file="${AGENTS}/konsey-${member}.md"
  [[ -f "${file}" ]] || fail "missing ${file}"
  tr -d '\r' < "${file}" | grep -qx "name: konsey-${member}" || fail "${file}: wrong name"
  diff <(printf '# %s\n' "${sections[@]}") <(tr -d '\r' < "${file}" | grep -E '^# ') >/dev/null || fail "${file}: headings missing or out of order"
  grep -q "konsey-${member}.md" .claude-plugin/plugin.json || fail "plugin.json does not list ${member}"
done
pass "All personas are present with the required structure"

# --- manifests and helper ---
python3 - <<'PY' || fail "invalid plugin manifest"
import json
plugin = json.load(open(".claude-plugin/plugin.json"))
market = json.load(open(".claude-plugin/marketplace.json"))
assert plugin["name"] == market["plugins"][0]["name"]
PY
skills/konsey/scripts/detect-providers.sh | python3 -c 'import json,sys; d=json.load(sys.stdin); assert d["provider_count"] == sum(p["available"] for p in d["providers"])' || fail "detect-providers.sh output is invalid"
if command -v shellcheck >/dev/null 2>&1; then shellcheck install.sh scripts/*.sh skills/konsey/scripts/*.sh; fi
for script in install.sh scripts/check.sh skills/konsey/scripts/detect-providers.sh; do
  [[ "$(git ls-files -s "${script}" | cut -c1-6)" == 100755 ]] || fail "${script} is not executable in git"
done
pass "Manifests, scripts and permissions are valid"

# --- installer ---
export HOME="${TMP}/home"
unset CLAUDE_CONFIG_DIR
mkdir -p "${HOME}"
./install.sh --dry-run >/dev/null
[[ -z "$(ls -A "${HOME}")" ]] || fail "--dry-run wrote files"
./install.sh --all --project "${TMP}/app" --target "${TMP}/other/skills" >/dev/null
for dir in "${HOME}/.agents/skills" "${HOME}/.claude/skills" "${HOME}/.gemini/config/skills" "${TMP}/app/.agents/skills" "${TMP}/other/skills"; do
  diff -r skills/konsey "${dir}/konsey" >/dev/null || fail "${dir}: incomplete install"
done
persona_body() { tr -d '\r' < "$1" | awk 'seen; /^# IDENTITY$/ { seen = 1 }'; }
for member in "${members[@]}"; do
  installed="${HOME}/.claude/agents/konsey-${member}.md"
  [[ "$(grep -c '^model: inherit$' "${installed}")" -eq 1 && "$(grep -cE '^(model|tools):' "${installed}")" -eq 2 ]] || fail "${installed}: wrong frontmatter"
  diff <(persona_body "${AGENTS}/konsey-${member}.md") <(persona_body "${installed}") >/dev/null || fail "${installed}: persona text changed"
done
if ./install.sh --target --dry-run >/dev/null 2>&1; then fail "--target accepted an option as a path"; fi
./install.sh --print > "${TMP}/print.txt"
[[ "$(grep -c '^# IDENTITY' "${TMP}/print.txt")" -eq "${#members[@]}" ]] || fail "--print must contain every persona"
pass "Every install target and --print work"

echo "All checks passed."
