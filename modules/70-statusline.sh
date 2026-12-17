#!/usr/bin/env bash
# Módulo 70-statusline: instala a statusline de https://github.com/paulopreto/claude_statusline.
#
# REVISÃO A FIXAR: SL_REV está vazia de propósito. Fixe um commit (de main, já mesclado)
# em SL_REV ou no ambiente. Sem ela o módulo recusa. Não depender de PR ainda não mesclado.
SL_REPO="${SL_REPO:-https://github.com/paulopreto/claude_statusline.git}"
SL_REV="${SL_REV:-943d502f5b64ceb916407dd2d60f64f8b56a2f20fd007e4ee11bfcf36dc1d2f1}"   # fixado: main de claude_statusline (inclui SL_NOACCOUNT)

run_70_statusline() {
  local cache="${XDG_CACHE_HOME:-$HOME/.cache}/vaila-claude-config/claude_statusline"

  if [ -z "$SL_REV" ]; then
    err "revisão a fixar: SL_REV está vazia. Recusando instalar a statusline sem commit fixado."
    return 1
  fi
  require_cmd git || return 1
  confirm "Instalar a statusline (claude_statusline @ $SL_REV)?" || return 0

  if [ "$DRY_RUN" = 1 ]; then
    dry_say "clonar/atualizar $SL_REPO em $cache, checkout $SL_REV e rodar install.sh dele"
    return 0
  fi

  if [ ! -d "$cache/.git" ]; then
    mkdir -p "$(dirname "$cache")"
    git clone --quiet "$SL_REPO" "$cache" </dev/null || { err "falha ao clonar $SL_REPO"; return 1; }
  fi
  git -C "$cache" fetch --quiet origin </dev/null || { err "falha ao buscar atualizações"; return 1; }
  git -C "$cache" checkout --quiet --detach "$SL_REV" </dev/null \
    || { err "revisão $SL_REV não encontrada em $SL_REPO"; return 1; }
  info "statusline em $(git -C "$cache" rev-parse --short HEAD)"

  [ -f "$cache/install.sh" ] || { err "install.sh ausente na revisão $SL_REV"; return 1; }
  bash "$cache/install.sh" </dev/null || { err "install.sh da statusline falhou"; return 1; }
}
