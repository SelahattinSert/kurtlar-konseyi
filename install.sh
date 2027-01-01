#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${HOME}/.claude"
CODEX_DIR="${HOME}/.codex"
ANTIGRAVITY_DIR="${HOME}/.gemini"
UNIVERSAL_DIR="${HOME}/.agents"
DRY_RUN=false
COPY_CONFIGS=false
PRINT=false
CHOSEN=false
CLAUDE=false
CODEX=false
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
  --codex                 Codex'e özel sürüm (~/.codex)
  --all                   universal + claude + antigravity
  --target KLASÖR         Başka bir ajanın yetenek klasörü (ör. ~/.kiro/skills)
  --project KLASÖR        Yalnız bir projeye kur (KLASÖR/.agents/skills)
  --print                 Kurmadan, hepsini tek metin olarak ekrana yaz
                          (dosya okuyamayan sohbetlere yapıştırmak için)

Seçenekler:
  --claude-dir, --codex-dir, --antigravity-dir, --universal-dir YOL
                          Varsayılan kök dizini değiştir
  --copy-configs          configs/ klasörünü de kur
  --dry-run               Dosya yazmadan yapılacakları göster
  --help                  Bu yardım

Eski adlar çalışır: --codex-only, --antigravity-only, --gemini, --gemini-only, --gemini-dir
USAGE
}

die() { echo "Hata: $1" >&2; exit 1; }
need_value() { [[ $# -ge 2 && -n "$2" ]] || die "$1 bir yol ister"; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --claude-dir) need_value "$@"; CLAUDE_DIR="$2"; shift ;;
    --codex-dir) need_value "$@"; CODEX_DIR="$2"; shift ;;
    --antigravity-dir|--gemini-dir) need_value "$@"; ANTIGRAVITY_DIR="$2"; shift ;;
    --universal-dir) need_value "$@"; UNIVERSAL_DIR="$2"; shift ;;
    --target) need_value "$@"; TARGETS+=("$2"); CHOSEN=true; shift ;;
    --project) need_value "$@"; TARGETS+=("$2/.agents/skills"); CHOSEN=true; shift ;;
    --claude) CLAUDE=true; CHOSEN=true ;;
    --codex|--codex-only) CODEX=true; CHOSEN=true ;;
    --antigravity|--antigravity-only|--gemini|--gemini-only) ANTIGRAVITY=true; CHOSEN=true ;;
    --universal) UNIVERSAL=true; CHOSEN=true ;;
    --all) UNIVERSAL=true; CLAUDE=true; ANTIGRAVITY=true; CHOSEN=true ;;
    --print) PRINT=true ;;
    --copy-configs) COPY_CONFIGS=true ;;
    --dry-run) DRY_RUN=true ;;
    --help|-h) usage; exit 0 ;;
    *) usage >&2; die "bilinmeyen seçenek: $1" ;;
  esac
  shift
done

shopt -s nullglob
agent_files=("${SCRIPT_DIR}"/agents/konsey-*.md)
script_files=("${SCRIPT_DIR}"/scripts/detect-*.sh)
config_files=("${SCRIPT_DIR}"/configs/*.yaml)
shopt -u nullglob
[[ ${#agent_files[@]} -gt 0 ]] || die "agents/ içinde konsey üyesi bulunamadı"

if [[ "${PRINT}" == true ]]; then
  # Drop the frontmatter: a chat window has no use for it.
  body() { tr -d '\r' < "$1" | awk 'NR==1 && $0=="---" {skip=1; next} skip && $0=="---" {skip=0; next} !skip'; }
  body "${SCRIPT_DIR}/SKILL.md"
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

run() {
  if [[ "${DRY_RUN}" == true ]]; then echo "[dry-run] $*"; else "$@"; fi
}

# install_skill LABEL SKILL_FILE SKILLS_DIR AGENTS_DIR(optional)
install_skill() {
  local label="$1" skill="${SCRIPT_DIR}/$2" dest="$3/konsey" file
  local agents="${4:-${dest}/agents}"
  [[ -f "${skill}" ]] || die "$2 bulunamadı"
  run mkdir -p "${dest}/scripts" "${agents}"
  run install -m 0644 "${skill}" "${dest}/SKILL.md"
  for file in "${agent_files[@]}"; do run install -m 0644 "${file}" "${agents}/"; done
  for file in ${script_files[@]+"${script_files[@]}"}; do run install -m 0755 "${file}" "${dest}/scripts/"; done
  if [[ "${COPY_CONFIGS}" == true ]]; then
    run mkdir -p "${dest}/configs"
    for file in ${config_files[@]+"${config_files[@]}"}; do run install -m 0644 "${file}" "${dest}/configs/"; done
  fi
  echo "  ${label}: ${#agent_files[@]} üye, ${dest}"
}

echo "Kurtlar Konseyi kuruluyor..."
[[ "${UNIVERSAL}" == true ]] && install_skill "Ortak klasör" SKILL.md "${UNIVERSAL_DIR}/skills"
[[ "${CLAUDE}" == true ]] && install_skill "Claude Code" SKILL.claude.md "${CLAUDE_DIR}/skills" "${CLAUDE_DIR}/agents"
[[ "${ANTIGRAVITY}" == true ]] && install_skill "Antigravity" SKILL.antigravity.md "${ANTIGRAVITY_DIR}/config/skills"
[[ "${CODEX}" == true ]] && install_skill "Codex" SKILL.codex.md "${CODEX_DIR}/skills"
for target in ${TARGETS[@]+"${TARGETS[@]}"}; do
  install_skill "Seçilen klasör" SKILL.md "${target%/}"
done

# Point out leftovers, never delete them.
for old in "${CLAUDE_DIR}/skills/council" "${CODEX_DIR}/skills/council"; do
  if grep -qi "karahanli" "${old}/SKILL.md" 2>/dev/null; then
    echo "  Not: Eski sürüm hâlâ duruyor: ${old} (artık kullanılmıyor, silebilirsiniz)."
  fi
done
if [[ "${UNIVERSAL}" == true && -f "${CODEX_DIR}/skills/konsey/SKILL.md" ]]; then
  echo "  Not: Codex iki klasörü de okur; ${CODEX_DIR}/skills/konsey fazladan görünebilir."
fi

if [[ "${DRY_RUN}" == true ]]; then
  echo "Deneme bitti; hiçbir dosya yazılmadı."
else
  echo "Kurulum tamamlandı. Yapay zekâ aracınızı yeniden başlatın ve /konsey yazın"
  echo "(komut yoksa: \"konseyi topla: ...\")."
fi
