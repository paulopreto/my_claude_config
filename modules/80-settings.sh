#!/usr/bin/env bash
# Módulo 80-settings: mescla config/settings.base.json em ~/.claude/settings.json.
# Só toca em enabledPlugins e env (chave a chave). Todo o resto do arquivo do usuário
# (hooks, statusLine, model, autoMode, advisorModel...) é preservado.
# Nunca substitui o arquivo inteiro. Valida com jq antes de mover o temporário.

SETTINGS_BASE="$REPO_DIR/config/settings.base.json"

run_80_settings() {
  local alvo="$HOME/.claude/settings.json" cur tmp cur_tmp=""

  require_cmd jq || return 1
  [ -f "$SETTINGS_BASE" ] || { err "base ausente: $SETTINGS_BASE"; return 1; }
  jq -e 'type == "object"' "$SETTINGS_BASE" >/dev/null || { err "settings.base.json não é um objeto JSON válido"; return 1; }
  confirm "Mesclar enabledPlugins e env de config/settings.base.json em $alvo?" || return 0

  if [ "$DRY_RUN" = 1 ]; then
    dry_say "mesclaria enabledPlugins e env em $alvo (backup antes de mudar)"
    return 0
  fi

  mkdir -p "$(dirname "$alvo")"
  if [ -f "$alvo" ]; then
    jq -e 'type == "object"' "$alvo" >/dev/null \
      || { err "$alvo não é um objeto JSON válido; abortado sem tocar no arquivo"; return 1; }
    cur="$alvo"
  else
    cur_tmp="$(mktemp)"
    printf '{}\n' > "$cur_tmp"
    cur="$cur_tmp"
  fi

  tmp="$(mktemp "$alvo.tmp.XXXXXX")"
  if ! jq -n --slurpfile c "$cur" --slurpfile b "$SETTINGS_BASE" '
      $c[0] as $cur | $b[0] as $base
      | $cur
      | .enabledPlugins = (($cur.enabledPlugins // {}) + ($base.enabledPlugins // {}))
      | .env = (($cur.env // {}) + ($base.env // {}))
    ' > "$tmp"; then
    [ -n "$cur_tmp" ] && rm -f "$cur_tmp"
    rm -f "$tmp"
    err "falha ao mesclar com jq; settings.json intacto"
    return 1
  fi
  [ -n "$cur_tmp" ] && rm -f "$cur_tmp"

  if ! jq -e 'type == "object"' "$tmp" >/dev/null; then
    rm -f "$tmp"
    err "resultado da mesclagem inválido; settings.json intacto"
    return 1
  fi

  if [ -f "$alvo" ] && cmp -s "$alvo" "$tmp"; then
    rm -f "$tmp"
    info "sem mudanças em $alvo"
    return 0
  fi

  backup_file "$alvo"
  chmod 644 "$tmp"
  mv "$tmp" "$alvo"
  info "mesclado: $alvo"
}
