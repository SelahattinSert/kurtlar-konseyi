#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="${SCRIPT_DIR}/skills/konsey"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-${HOME}/.claude}"
ANTIGRAVITY_DIR="${HOME}/.gemini"
UNIVERSAL_DIR="${HOME}/.agents"
DRY_RUN=false
PRINT=false
CHOSEN=false
CLAUDE=false
ANTIGRAVITY=false
UNIVERSAL=false
TARGETS=()

usage() {
  cat <<'USAGE'
Kullanım: ./install.sh [hedefler] [seçenekler]

Hedef vermezseniz: ortak yetenek klasörüne (~/.agents/skills) kurar; bilgisayarda
Claude Code veya Antigravity varsa onlara da kurar.

Hedefler (birden fazla verilebilir):
  --universal             ~/.agents/skills: Codex, Cursor, Gemini CLI, GitHub Copilot,
                          OpenCode, Windsurf, Cline, Goose, Amp ve bu klasörü okuyan diğerleri
  --claude                Claude Code (~/.claude)
  --antigravity           Antigravity (~/.gemini/config)
  --all                   Üçü birden
  --target KLASÖR         Başka bir ajanın yetenek klasörü (ör. ~/.kiro/skills)
  --project KLASÖR        Yalnız bir projeye kur (KLASÖR/.agents/skills)
  --print                 Kurmadan, hepsini tek metin olarak ekrana yaz
                          (dosya okuyamayan sohbetlere yapıştırmak için)

Seçenekler:
  --claude-dir, --antigravity-dir, --universal-dir YOL
                          Varsayılan kök dizini değiştir
  --dry-run               Dosya yazmadan yapılacakları göster
  --help                  Bu yardım
USAGE
}

die() { echo "Hata: $1" >&2; exit 1; }
need_value() { [[ $# -ge 2 && -n "$2" && "$2" != -* ]] || die "$1 bir yol ister"; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --claude-dir) need_value "$@"; CLAUDE_DIR="$2"; shift ;;
    --antigravity-dir) need_value "$@"; ANTIGRAVITY_DIR="$2"; shift ;;
    --universal-dir) need_value "$@"; UNIVERSAL_DIR="$2"; shift ;;
    --target) need_value "$@"; TARGETS+=("$2"); CHOSEN=true; shift ;;
    --project) need_value "$@"; TARGETS+=("$2/.agents/skills"); CHOSEN=true; shift ;;
    --claude) CLAUDE=true; CHOSEN=true ;;
    --antigravity|--antigravity-only) ANTIGRAVITY=true; CHOSEN=true ;;
    --universal|--codex|--codex-only) UNIVERSAL=true; CHOSEN=true ;;
    --all) UNIVERSAL=true; CLAUDE=true; ANTIGRAVITY=true; CHOSEN=true ;;
    --print) PRINT=true ;;
    --dry-run) DRY_RUN=true ;;
    --help|-h) usage; exit 0 ;;
    *) usage >&2; die "bilinmeyen seçenek: $1" ;;
  esac
  shift
done

shopt -s nullglob
agent_files=("${SOURCE}"/agents/konsey-*.md)
shopt -u nullglob
[[ -f "${SOURCE}/SKILL.md" && ${#agent_files[@]} -gt 0 ]] || die "skills/konsey eksik; depoyu yeniden indirin"

if [[ "${PRINT}" == true ]]; then
  # Drop the frontmatter: a chat window has no use for it.
  body() { tr -d '\r' < "$1" | awk 'NR==1 && $0=="---" {skip=1; next} skip && $0=="---" {skip=0; next} !skip'; }
  body "${SOURCE}/SKILL.md"
  for agent_file in "${agent_files[@]}"; do
    printf '\n\n===== PERSONA FILE: %s =====\n\n' "$(basename "${agent_file}")"
    body "${agent_file}"
  done
  exit 0
fi

if [[ "${CHOSEN}" == false ]]; then
  UNIVERSAL=true
  if [[ -d "${CLAUDE_DIR}" ]] || command -v claude >/dev/null 2>&1; then CLAUDE=true; fi
  if [[ -d "${ANTIGRAVITY_DIR}/config" ]] || command -v agy >/dev/null 2>&1; then ANTIGRAVITY=true; fi
fi

# install_skill LABEL SKILLS_DIR
install_skill() {
  local dest="$2/konsey" file
  echo "  $1: ${#agent_files[@]} üye, ${dest}"
  [[ "${DRY_RUN}" == false ]] || return 0
  mkdir -p "${dest}"
  cp -R "${SOURCE}/." "${dest}/"
}

# Claude Code also gets the members as agent types: on the session's own model,
# with tools that can read and search but not change anything.
install_claude_agents() {
  local file name
  echo "  Claude Code ajanları: ${CLAUDE_DIR}/agents"
  [[ "${DRY_RUN}" == false ]] || return 0
  mkdir -p "${CLAUDE_DIR}/agents"
  for file in "${agent_files[@]}"; do
    name="$(basename "${file}")"
    tr -d '\r' < "${file}" | awk '
      /^---$/ && ++fence == 2 { print "model: inherit"; print "tools: Read, Grep, Glob, WebSearch, WebFetch" }
      fence == 1 && /^(model|tools|provider_affinity):/ { next }
      { print }
    ' > "${CLAUDE_DIR}/agents/${name}"
  done
}

echo "Kurtlar Konseyi kuruluyor..."
if [[ "${UNIVERSAL}" == true ]]; then install_skill "Ortak klasör" "${UNIVERSAL_DIR}/skills"; fi
if [[ "${CLAUDE}" == true ]]; then
  install_skill "Claude Code" "${CLAUDE_DIR}/skills"
  install_claude_agents
fi
if [[ "${ANTIGRAVITY}" == true ]]; then install_skill "Antigravity" "${ANTIGRAVITY_DIR}/config/skills"; fi
for target in ${TARGETS[@]+"${TARGETS[@]}"}; do install_skill "Seçilen klasör" "${target%/}"; done

# Point out older copies that could answer to the same command, never delete them.
for old in "${CLAUDE_DIR}/skills/council" "${HOME}/.codex/skills/council" "${HOME}/.codex/skills/konsey" \
  "${ANTIGRAVITY_DIR}/config/plugins/kurtlar-konseyi"; do
  if grep -rqi "karahanli" "${old}" 2>/dev/null; then
    echo "  Not: Eski bir kopya duruyor: ${old} (yenisiyle karışabilir, silebilirsiniz)."
  fi
done

if [[ "${DRY_RUN}" == true ]]; then
  echo "Deneme bitti; hiçbir dosya yazılmadı."
else
  echo "Kurulum tamamlandı. Yapay zekâ aracınızı yeniden başlatın ve /konsey yazın"
  echo "(komut yoksa: \"konseyi topla: ...\")."
fi
