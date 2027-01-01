#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${REPO_DIR}"

echo "== Council Simulation Checklist =="

pass() { echo "[PASS] $1"; }
fail() { echo "[FAIL] $1"; exit 1; }
warn() { echo "[WARN] $1"; }

# --- File existence checks ---

[[ -f "SKILL.md" ]] || fail "SKILL.md (universal) is missing"
[[ -f "SKILL.claude.md" ]] || fail "SKILL.claude.md is missing"
pass "SKILL.claude.md exists"
[[ -f "SKILL.codex.md" ]] || fail "SKILL.codex.md is missing"
pass "SKILL.codex.md exists"

if compgen -G "agents/konsey-*.md" >/dev/null; then
  agent_count=$(python3 -c "import glob; print(len(glob.glob('agents/konsey-*.md')))" 2>/dev/null || echo "unknown")
  pass "Agent definitions found (count=${agent_count})"
else
  fail "No agent definitions found under agents/konsey-*.md"
fi

[[ -f "configs/provider-model-slots.example.yaml" ]] || fail "configs/provider-model-slots.example.yaml is missing"
pass "Provider/model slot template exists"

[[ -f "CLAUDE.md" ]] || warn "CLAUDE.md is missing (recommended for project conventions)"

# --- SKILL.claude.md content checks ---

grep -q "ic-savas" SKILL.claude.md || fail "ic-savas profile missing in SKILL.claude.md"
pass "ic-savas profile documented in SKILL.claude.md"

grep -q "sakin-guc" SKILL.claude.md || fail "sakin-guc profile missing in SKILL.claude.md"
pass "sakin-guc profile documented in SKILL.claude.md"

grep -q -- "--models" SKILL.claude.md || fail "--models flag missing in SKILL.claude.md"
pass "--models flag documented in SKILL.claude.md"

grep -q -- "--quick" SKILL.claude.md || fail "--quick flag missing in SKILL.claude.md"
pass "--quick mode documented in SKILL.claude.md"

grep -q -- "--duo" SKILL.claude.md || fail "--duo flag missing in SKILL.claude.md"
pass "--duo mode documented in SKILL.claude.md"

grep -q "CHECKPOINT" SKILL.claude.md || fail "Execution checkpoints missing in SKILL.claude.md"
pass "Execution checkpoints present in SKILL.claude.md"

grep -q "VERIFY" SKILL.claude.md || fail "Verification steps missing in SKILL.claude.md"
pass "Verification steps present in SKILL.claude.md"

# Round 2 anonymization (issue #17) — protect against silent regression
grep -q "ANONYMIZED" SKILL.claude.md || fail "Round 2 anonymization missing in SKILL.claude.md (issue #17)"
grep -q "Member A" SKILL.claude.md || fail "Member-label vocabulary missing in SKILL.claude.md (issue #17)"
pass "Round 2 anonymization wired in SKILL.claude.md"

grep -q "anonymiz" SKILL.codex.md || fail "Round 2 anonymization missing in SKILL.codex.md (issue #17)"
pass "Round 2 anonymization wired in SKILL.codex.md"

# Anti-conformity directive (issue #19) — must be in every Round 2 prompt
ac_count_skill=$(grep -c "Anti-conformity directive" SKILL.claude.md || true)
if [[ "$ac_count_skill" -lt 3 ]]; then
  fail "Anti-conformity directive missing from one or more Round 2 prompts in SKILL.claude.md (issue #19; expected ≥3 occurrences, found ${ac_count_skill})"
fi
pass "Anti-conformity directive present in all 3 Round 2 prompts in SKILL.claude.md"

grep -q "Anti-conformity directive" SKILL.codex.md || fail "Anti-conformity directive missing in SKILL.codex.md (issue #19)"
pass "Anti-conformity directive present in SKILL.codex.md"

# Chairman role (issue #18) — must be wired into STEP 1.7, STEP 7, flags, and Codex
grep -q "STEP 1.7" SKILL.claude.md || fail "Chairman selection step missing in SKILL.claude.md (issue #18)"
grep -q -- "--chairman" SKILL.claude.md || fail "--chairman flag missing in SKILL.claude.md (issue #18)"
grep -q "CHAIRMAN" SKILL.claude.md || fail "Chairman synthesis step missing in SKILL.claude.md (issue #18)"
pass "Chairman role wired in SKILL.claude.md (STEP 1.7 + --chairman flag + synthesis step)"

grep -q -i "chairman" SKILL.codex.md || fail "Chairman role missing in SKILL.codex.md (issue #18)"
pass "Chairman role wired in SKILL.codex.md"

grep -q "chairman_defaults" configs/auto-route-defaults.yaml || fail "chairman_defaults block missing in auto-route-defaults.yaml (issue #18)"
pass "Chairman defaults configured in auto-route-defaults.yaml"

# Verdict actionability sections (issue #21)
grep -q "Acceptable Compromises" SKILL.claude.md || fail "Acceptable Compromises section missing in SKILL.claude.md (issue #21)"
grep -q "Kill Criteria" SKILL.claude.md || fail "Kill Criteria section missing in SKILL.claude.md (issue #21)"
grep -q "Concrete Next Step" SKILL.claude.md || fail "Concrete Next Step section missing in SKILL.claude.md (issue #21)"
pass "Verdict actionability sections present in SKILL.claude.md (Acceptable Compromises / Kill Criteria / Concrete Next Step)"

grep -q "Acceptable Compromises" SKILL.codex.md || fail "Acceptable Compromises missing in SKILL.codex.md (issue #21)"
grep -q "Kill Criteria" SKILL.codex.md || fail "Kill Criteria missing in SKILL.codex.md (issue #21)"
grep -q "Concrete Next Step" SKILL.codex.md || fail "Concrete Next Step missing in SKILL.codex.md (issue #21)"
pass "Verdict actionability sections present in SKILL.codex.md"

# OpenAI-compatible API archetype (issue #16) — must be wired in dispatch + routing
grep -q "openai_compatible_api" SKILL.claude.md || fail "openai_compatible_api archetype missing in SKILL.claude.md (issue #16)"
grep -q "base_url" SKILL.claude.md || fail "base_url handling missing in SKILL.claude.md (issue #16)"
grep -q "api_key_env" SKILL.claude.md || fail "api_key_env handling missing in SKILL.claude.md (issue #16)"
pass "openai_compatible_api archetype wired in SKILL.claude.md (dispatch + base_url + api_key_env)"

grep -q "openai_compatible_api\|openai-compatible\|OpenAI-Compatible" SKILL.codex.md || fail "openai_compatible_api archetype missing in SKILL.codex.md (issue #16)"
pass "openai_compatible_api archetype wired in SKILL.codex.md"

# Session Metadata schema (issue #7 Phase 1)
grep -q "Session Metadata" SKILL.claude.md || fail "Session Metadata block missing in SKILL.claude.md (issue #7)"
grep -q "schema_version: 1" SKILL.claude.md || fail "schema_version: 1 marker missing in SKILL.claude.md Session Metadata (issue #7)"
pass "Session Metadata schema wired in SKILL.claude.md"

grep -q "Session Metadata\|session metadata\|session_metadata" SKILL.codex.md || fail "Session Metadata missing in SKILL.codex.md (issue #7)"
pass "Session Metadata referenced in SKILL.codex.md"

# --- Agent structure checks ---

required_sections=("IDENTITY" "GROUNDING PROTOCOL" "WHAT YOU SEE AND WHAT YOU MISS" "RELATIONS WITH THE COUNCIL" "ANALYTICAL METHOD" "OUTPUT FORMAT (WHEN DELIBERATING)")

agent_structure_ok=true
for agent_file in agents/konsey-*.md; do
  agent_name=$(basename "${agent_file}" .md)
  for section in "${required_sections[@]}"; do
    if ! tr -d '\r' < "${agent_file}" | grep -qxF "# ${section}"; then
      warn "${agent_name}: missing section '${section}'"
      agent_structure_ok=false
    fi
  done
done

if [[ "${agent_structure_ok}" == true ]]; then
  pass "All agents have consistent section structure"
else
  fail "Some agents have inconsistent section structure (see warnings above)"
fi

# --- Grounding protocol placement check ---

grounding_early=true
for agent_file in agents/konsey-*.md; do
  agent_name=$(basename "${agent_file}" .md)
  grounding_line=$(grep -n "^# GROUNDING PROTOCOL" "${agent_file}" 2>/dev/null | head -1 | cut -d: -f1 || echo "999")
  method_line=$(grep -n "^# ANALYTICAL METHOD" "${agent_file}" 2>/dev/null | head -1 | cut -d: -f1 || echo "0")
  if [[ "${grounding_line}" -gt "${method_line}" ]] && [[ "${method_line}" -gt 0 ]]; then
    warn "${agent_name}: Grounding Protocol appears after Analytical Method (should be before)"
    grounding_early=false
  fi
done

if [[ "${grounding_early}" == true ]]; then
  pass "Grounding protocols placed before Analytical Method in all agents"
fi

# --- Triad member validation ---

for member_name in karahanli lazziya husrev testere nizamettin samuel kilic; do
  if [[ ! -f "agents/konsey-${member_name}.md" ]]; then
    fail "Missing agent file for triad member: konsey-${member_name}.md"
  fi
done
pass "All triad member agent files present"

# --- Verdict template dedup check ---

if grep -q "^{" demos/verdict-template.md 2>/dev/null; then
  warn "demos/verdict-template.md still contains template placeholders (should point to SKILL.claude.md)"
fi
pass "Verdict template dedup check done"

# --- Auto-routing checks ---

[[ -f "scripts/detect-providers.sh" ]] || fail "scripts/detect-providers.sh is missing"
[[ -x "scripts/detect-providers.sh" ]] || fail "scripts/detect-providers.sh is not executable"
pass "detect-providers.sh exists and is executable"

if detect_output="$(bash scripts/detect-providers.sh 2>/dev/null)"; then
  if echo "$detect_output" | grep -q '"provider_count"'; then
    pass "detect-providers.sh produces valid JSON"
  else
    fail "detect-providers.sh output missing provider_count field"
  fi
else
  fail "detect-providers.sh exited with error"
fi

[[ -f "configs/auto-route-defaults.yaml" ]] || fail "configs/auto-route-defaults.yaml is missing"
pass "Auto-route defaults config exists"

grep -q -- "--no-auto-route" SKILL.claude.md || fail "--no-auto-route flag missing in SKILL.claude.md"
pass "--no-auto-route flag documented in SKILL.claude.md"

grep -q -- "--dry-route" SKILL.claude.md || fail "--dry-route flag missing in SKILL.claude.md"
pass "--dry-route flag documented in SKILL.claude.md"

affinity_count=0
for agent_file in agents/konsey-*.md; do
  if grep -q "provider_affinity" "$agent_file" 2>/dev/null; then
    ((affinity_count+=1))
  fi
done
if [[ "$affinity_count" -eq "$agent_count" ]]; then
  pass "All agents have provider_affinity in frontmatter"
else
  warn "Only ${affinity_count}/${agent_count} agents have provider_affinity"
fi

# --- Identity checks: the fork must not fall back to upstream names ---

for skill_file in SKILL.md SKILL.claude.md SKILL.codex.md SKILL.antigravity.md; do
  grep -qx "name: konsey" "${skill_file}" || fail "${skill_file}: skill name must be konsey"
  if grep -nE '/council|council-\{name\}|skills/council|Socrates|Torvalds|18 members' "${skill_file}"; then
    fail "${skill_file}: leftover upstream names (see lines above)"
  fi
  grep -qE "Voice Contract|Ses Sözleşmesi" "${skill_file}" || fail "${skill_file}: voice contract missing"
done
pass "Skills are named konsey and carry no upstream leftovers"

# --- Install script checks ---

[[ -x install.sh ]] || fail "install.sh is not executable"

LOG_DIR="$(mktemp -d)"
trap 'rm -rf "${LOG_DIR}"' EXIT

if command -v shellcheck >/dev/null 2>&1; then
  shellcheck install.sh
  pass "shellcheck passed for install.sh"
else
  warn "shellcheck not installed; skipped"
fi

./install.sh --dry-run >"${LOG_DIR}/dry-run.log"
grep -q "Ortak klasör: 7 üye" "${LOG_DIR}/dry-run.log" || fail "default install must cover the shared skills directory"
pass "install.sh --dry-run completed"

# Real install into a throwaway directory: every client must get the same /konsey skill
./install.sh --claude-dir "${LOG_DIR}/claude" --codex-dir "${LOG_DIR}/codex" --antigravity-dir "${LOG_DIR}/gemini" \
  --universal-dir "${LOG_DIR}/agents" --all --codex --project "${LOG_DIR}/app" --target "${LOG_DIR}/other/skills" --copy-configs >/dev/null
for pair in agents/skills:SKILL.md app/.agents/skills:SKILL.md other/skills:SKILL.md \
  claude/skills:SKILL.claude.md codex/skills:SKILL.codex.md gemini/config/skills:SKILL.antigravity.md; do
  installed="${LOG_DIR}/${pair%%:*}/konsey"
  cmp -s "${pair##*:}" "${installed}/SKILL.md" || fail "${pair%%:*}: wrong or missing skill file"
  [[ -f "${installed}/configs/auto-route-defaults.yaml" ]] || fail "${pair%%:*}: configs not installed"
  agents_dir="${installed}/agents"
  [[ "${pair}" == claude/* ]] && agents_dir="${LOG_DIR}/claude/agents"
  for agent_file in agents/konsey-*.md; do
    cmp -s "${agent_file}" "${agents_dir}/$(basename "${agent_file}")" || fail "${agents_dir}: $(basename "${agent_file}") missing or different"
  done
done
pass "Installed skill and agents verified for every target"

./install.sh --print >"${LOG_DIR}/print.txt"
[[ "$(grep -c '^===== PERSONA FILE: ' "${LOG_DIR}/print.txt")" -eq 7 ]] || fail "--print must contain all 7 personas"
[[ "$(grep -c '^# IDENTITY' "${LOG_DIR}/print.txt")" -eq 7 ]] || fail "--print lost a persona body"
pass "install.sh --print produces one complete document"

echo
echo "Checklist complete."
