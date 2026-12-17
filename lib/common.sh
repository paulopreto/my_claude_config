#!/usr/bin/env bash
# Funções compartilhadas do instalador. Carregado por install.sh e pelos módulos.
# Compatível com bash 3.2 (macOS): sem arrays vazios sob `set -u`, sem `declare -A`, sem `mapfile`.

DRY_RUN="${DRY_RUN:-0}"
ASSUME_YES="${ASSUME_YES:-0}"
ALLOW_UNPINNED="${ALLOW_UNPINNED:-0}"
TS="${TS:-$(date +%Y%m%d-%H%M%S)}"

log()  { printf '%s\n' "$*"; }
info() { printf '  %s\n' "$*"; }
warn() { printf 'AVISO: %s\n' "$*" >&2; }
err()  { printf 'ERRO: %s\n' "$*" >&2; }
step() { printf '\n== %s\n' "$*"; }
dry_say() { printf '  [dry-run] %s\n' "$*"; }

have() { command -v "$1" >/dev/null 2>&1; }

require_cmd() {
  if have "$1"; then return 0; fi
  err "comando '$1' não encontrado. Rode o módulo 10-prereqs para ver como instalar."
  return 1
}

os_name() {
  case "$(uname -s)" in
    Darwin) echo macos ;;
    Linux)  echo linux ;;
    *)      echo other ;;
  esac
}

# run "descrição" comando args...
# Em --dry-run só mostra o comando. Caso contrário executa.
run() {
  local desc="$1"
  shift
  if [ "$DRY_RUN" = 1 ]; then
    dry_say "$desc: $*"
    return 0
  fi
  info "$desc"
  "$@"
}

# confirm "pergunta"  -> 0 = sim, 1 = não.
# --dry-run: sempre 0 (só mostra). --yes: sempre 0. Sem terminal e sem --yes: 1 (pula).
confirm() {
  local pergunta="$1" resp
  if [ "$DRY_RUN" = 1 ] || [ "$ASSUME_YES" = 1 ]; then return 0; fi
  if [ ! -t 0 ]; then
    warn "sem terminal interativo e sem --yes: pulando ($pergunta)"
    return 1
  fi
  read -r -p "$pergunta [s/N] " resp || return 1
  case "$resp" in
    s|S|y|Y|sim|yes) return 0 ;;
    *) return 1 ;;
  esac
}

# backup_file arquivo -> copia para arquivo.bak-AAAAmmdd-HHMMSS antes de sobrescrever.
backup_file() {
  local arq="$1" dest
  [ -e "$arq" ] || return 0
  dest="$arq.bak-$TS"
  if [ "$DRY_RUN" = 1 ]; then
    dry_say "backup: $arq -> $dest"
    return 0
  fi
  cp -p "$arq" "$dest"
  info "backup: $dest"
}

# write_if_changed arquivo conteudo
# Escreve o conteúdo (sem quebra final extra) só se for diferente; faz backup antes.
write_if_changed() {
  local arq="$1" conteudo="$2" tmp
  if [ -f "$arq" ] && [ "$(cat "$arq")" = "$conteudo" ]; then
    info "sem mudança: $arq"
    return 0
  fi
  if [ "$DRY_RUN" = 1 ]; then
    dry_say "escreveria: $arq"
    return 0
  fi
  mkdir -p "$(dirname "$arq")"
  backup_file "$arq"
  tmp="$(mktemp "$arq.tmp.XXXXXX")"
  printf '%s\n' "$conteudo" > "$tmp"
  chmod 644 "$tmp"
  mv "$tmp" "$arq"
  info "escrito: $arq"
}
