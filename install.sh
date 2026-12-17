#!/usr/bin/env bash
# Instalador portátil (Linux e macOS) do Claude Code configurado.
#
# Uso:
#   bash install.sh [--dry-run] [--only <módulo>] [--skip <módulo>] [--yes] [--allow-unpinned]
#
#   --dry-run          só mostra o que faria; não escreve nada
#   --only <módulo>    roda só este módulo (ex.: 80-settings ou 80)
#   --skip <módulo>    pula este módulo
#   --yes              não pergunta antes de cada módulo
#   --allow-unpinned   permite instalar ai-memory sem revisão fixada (NÃO reprodutível)
#
# Módulos (ordem): 10-prereqs 20-ai-memory 30-graphify 40-kit-orquestrador
#                  50-skills 60-plugins 70-statusline 80-settings

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export REPO_DIR

# shellcheck source=lib/common.sh
. "$REPO_DIR/lib/common.sh"

MODULES="10-prereqs 20-ai-memory 30-graphify 40-kit-orquestrador 50-skills 60-plugins 70-statusline 80-settings"

ONLY=""
SKIP=""

usage() {
  cat <<'EOF'
Uso: bash install.sh [--dry-run] [--only <módulo>] [--skip <módulo>] [--yes] [--allow-unpinned]

  --dry-run          só mostra o que faria; não escreve nada
  --only <módulo>    roda só este módulo (ex.: 80-settings ou 80)
  --skip <módulo>    pula este módulo
  --yes              não pergunta antes de cada módulo
  --allow-unpinned   permite instalar ai-memory sem revisão fixada (NÃO reprodutível)
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --yes|-y) ASSUME_YES=1 ;;
    --allow-unpinned) ALLOW_UNPINNED=1 ;;
    --only)
      [ $# -ge 2 ] || { err "--only exige um módulo"; exit 2; }
      shift
      ONLY="$1"
      ;;
    --skip)
      [ $# -ge 2 ] || { err "--skip exige um módulo"; exit 2; }
      shift
      SKIP="$1"
      ;;
    -h|--help) usage; exit 0 ;;
    *) err "opção desconhecida: $1"; usage >&2; exit 2 ;;
  esac
  shift
done

export DRY_RUN ASSUME_YES ALLOW_UNPINNED TS

# selected módulo -> 0 se deve rodar
selected() {
  local m="$1" curto="${1%%-*}"
  if [ -n "$ONLY" ] && [ "$m" != "$ONLY" ] && [ "$curto" != "$ONLY" ]; then return 1; fi
  if [ -n "$SKIP" ] && { [ "$m" = "$SKIP" ] || [ "$curto" = "$SKIP" ]; }; then return 1; fi
  return 0
}

if [ "$DRY_RUN" = 1 ]; then log "MODO DRY-RUN: nada será escrito."; fi

FAILED=""
for m in $MODULES; do
  selected "$m" || continue
  arq="$REPO_DIR/modules/$m.sh"
  if [ ! -f "$arq" ]; then
    err "módulo ausente: $arq"
    FAILED="$FAILED $m"
    continue
  fi
  # shellcheck source=/dev/null
  . "$arq"
  fn="run_$(printf '%s' "$m" | tr '-' '_')"
  step "$m"
  if ! "$fn"; then
    warn "módulo $m terminou com falha"
    FAILED="$FAILED $m"
  fi
done

step "Resumo"
if [ -n "$FAILED" ]; then
  err "módulos com falha:$FAILED"
  exit 1
fi
log "Concluído."
