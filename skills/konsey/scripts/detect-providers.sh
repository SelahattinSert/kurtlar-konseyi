#!/usr/bin/env bash
# Prints which command-line AI tools are installed, as JSON. Sends nothing anywhere.
set -euo pipefail

entries=""
count=0
for pair in claude:claude codex:codex antigravity:agy gemini:gemini ollama:ollama; do
  available=false
  if command -v "${pair#*:}" >/dev/null 2>&1; then
    available=true
    count=$((count + 1))
  fi
  entries+="${entries:+,}{\"name\":\"${pair%%:*}\",\"command\":\"${pair#*:}\",\"available\":${available}}"
done
printf '{"providers":[%s],"provider_count":%d}\n' "${entries}" "${count}"
