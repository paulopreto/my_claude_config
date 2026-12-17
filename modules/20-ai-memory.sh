#!/usr/bin/env bash
# Módulo 20-ai-memory: memória de longo prazo (https://github.com/akitaonrails/ai-memory).
#
# REVISÃO A FIXAR: AI_MEMORY_REV está vazia de propósito. Fixe um commit revisado
# (pode vir do ambiente: AI_MEMORY_REV=<commit> bash install.sh --only 20).
# Sem ela o módulo recusa instalar, a menos que se use --allow-unpinned.
AI_MEMORY_REPO="${AI_MEMORY_REPO:-https://github.com/akitaonrails/ai-memory}"
AI_MEMORY_REV="${AI_MEMORY_REV:-032ec2fc0394bc8f6553868d136c12c45ceff3bf}"   # fixado: ai-memory-cli 2.3.2 (último commit com essa versão)

run_20_ai_memory() {
  local aim="${CARGO_HOME:-$HOME/.cargo}/bin/ai-memory" unit_dir unit conteudo

  if [ -z "$AI_MEMORY_REV" ]; then
    warn "revisão a fixar: AI_MEMORY_REV está vazia."
    if [ "$ALLOW_UNPINNED" != 1 ]; then
      err "recusando instalar ai-memory sem revisão fixada (defina AI_MEMORY_REV ou use --allow-unpinned)."
      return 1
    fi
    warn "--allow-unpinned: instalando do HEAD do repositório (NÃO reprodutível)."
  fi

  require_cmd cargo || return 1
  confirm "Instalar ai-memory (cargo), inicializar e configurar hooks/MCP/instruções do Claude Code?" || return 0

  if [ -n "$AI_MEMORY_REV" ]; then
    run "cargo install ai-memory-cli @ $AI_MEMORY_REV" \
      cargo install --git "$AI_MEMORY_REPO" --rev "$AI_MEMORY_REV" --locked ai-memory-cli
  else
    run "cargo install ai-memory (HEAD, não fixado)" \
      cargo install --git "$AI_MEMORY_REPO" --locked ai-memory-cli
  fi

  # Sem --force: não sobrescreve um config.toml existente (preserva o pepper de autenticação da máquina).
  run "ai-memory init" "$aim" init

  if [ "$(os_name)" = linux ]; then
    unit_dir="$HOME/.config/systemd/user"
    unit="$unit_dir/ai-memory.service"
    conteudo="[Unit]
Description=ai-memory MCP server (HTTP, loopback)
Documentation=https://github.com/akitaonrails/ai-memory
After=network-online.target

[Service]
Type=simple
ExecStart=$aim serve --transport http
Restart=on-failure
RestartSec=3

[Install]
WantedBy=default.target"
    write_if_changed "$unit" "$conteudo" || return 1
    run "systemd --user daemon-reload" systemctl --user daemon-reload || return 1
    run "systemd --user enable --now ai-memory" systemctl --user enable --now ai-memory.service || return 1
  else
    warn "serviço não suportado nesta versão (macOS): suba o servidor manualmente com '$aim serve --transport http'."
  fi

  run "hooks claude-code" "$aim" install-hooks --agent claude-code --apply || return 1
  run "MCP claude-code" "$aim" install-mcp --client claude-code --apply || return 1

  # Instruções vão para o CLAUDE.md GLOBAL (~/.claude/CLAUDE.md), não para o CWD.
  backup_file "$HOME/.claude/CLAUDE.md"
  run "instruções ai-memory em ~/.claude/CLAUDE.md" \
    "$aim" install-instructions --target "$HOME/.claude/CLAUDE.md" || return 1
}
