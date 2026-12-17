#!/usr/bin/env bash
# Módulo 40-kit-orquestrador: instala o modo Deus (orquestrador + executor + auto-improve).
# Não baixa nada: usa a cópia que está em kit-orquestrador/ do próprio repositório.
# Usa --copiar (cópias, não links), porque o repositório pode não ficar no lugar final.

KIT_DIR="$REPO_DIR/kit-orquestrador"

run_40_kit_orquestrador() {
  if [ ! -f "$KIT_DIR/instalar.sh" ]; then
    err "kit ausente: $KIT_DIR/instalar.sh não existe."
    return 1
  fi
  # instalar.sh não tem prompts interativos; só aceita --copiar, --remover ou nenhum argumento.
  confirm "Instalar kit-orquestrador (agents, skill auto-improve, ~/.local/bin/orq)?" || return 0
  run "kit-orquestrador --copiar" bash "$KIT_DIR/instalar.sh" --copiar || return 1
}
