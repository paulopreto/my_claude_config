#!/usr/bin/env bash
# Módulo 60-plugins: instala plugins de plugins.txt no escopo do usuário.
# Formato de cada linha: plugin@marketplace | estado   (estado: enabled | disabled)
# Superpowers fica DESATIVADO (estado disabled).

PLUGINS_FILE="$REPO_DIR/plugins.txt"

run_60_plugins() {
  local plugin estado linha falhas=""
  require_cmd claude || return 1
  [ -f "$PLUGINS_FILE" ] || { err "arquivo ausente: $PLUGINS_FILE"; return 1; }
  confirm "Instalar os plugins de plugins.txt (escopo user)?" || return 0

  while IFS= read -r -u 3 linha || [ -n "$linha" ]; do
    linha="${linha%%#*}"
    case "$linha" in
      *[![:space:]]*) ;;
      *) continue ;;
    esac
    IFS='|' read -r plugin estado <<EOF
$linha
EOF
    plugin="${plugin//[[:space:]]/}"
    estado="${estado//[[:space:]]/}"

    # Se já estiver instalado, o claude pode devolver erro: não interrompe, só avisa.
    if ! run "plugin $plugin" claude plugin install "$plugin" --scope user </dev/null; then
      warn "install de $plugin retornou erro (já instalado?). Confira com 'claude plugin list'."
    fi

    case "$estado" in
      disabled)
        if ! run "desativar $plugin" claude plugin disable "$plugin" --scope user </dev/null; then
          warn "não foi possível desativar $plugin (já desativado?)."
          falhas="$falhas $plugin"
        fi
        ;;
      enabled|"") ;;
      *) warn "estado desconhecido '$estado' para $plugin (use enabled ou disabled)" ;;
    esac
  done 3< "$PLUGINS_FILE"

  if [ -n "$falhas" ]; then
    err "plugins que não puderam ser desativados:$falhas"
    return 1
  fi
}
