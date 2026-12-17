#!/usr/bin/env bash
# Módulo 10-prereqs: verifica pré-requisitos e mostra como instalar os que faltam.
# Não instala nada sozinho (nem com --yes): instalação de sistema exige sudo e escolha do usuário.

prereq_hint() {
  local os="$1" cmd="$2"
  case "$cmd:$os" in
    jq:linux)        echo "sudo apt install jq   (ou: sudo dnf install jq)" ;;
    jq:macos)        echo "brew install jq" ;;
    uv:*)            echo "curl -LsSf https://astral.sh/uv/install.sh | sh" ;;
    node:linux|npx:linux) echo "instale Node LTS (ex.: https://github.com/nvm-sh/nvm e 'nvm install --lts')" ;;
    node:macos|npx:macos) echo "brew install node" ;;
    cargo:*)         echo "curl https://sh.rustup.rs -sSf | sh" ;;
    claude:*)        echo "npm install -g @anthropic-ai/claude-code   (ou o instalador nativo da Anthropic)" ;;
    git:linux)       echo "sudo apt install git   (ou: sudo dnf install git)" ;;
    git:macos)       echo "xcode-select --install   (ou: brew install git)" ;;
    *)               echo "instale '$cmd' pelo gerenciador de pacotes do sistema" ;;
  esac
}

run_10_prereqs() {
  local os faltando="" cmd
  os="$(os_name)"
  info "sistema: $os"

  if [ "${BASH_VERSINFO[0]:-0}" -lt 4 ]; then
    warn "bash ${BASH_VERSION:-?} é antigo (macOS usa 3.2). Os scripts rodam, mas recomenda-se 'brew install bash'."
  fi

  for cmd in jq uv node npx cargo claude git; do
    if have "$cmd"; then
      info "ok: $cmd ($(command -v "$cmd"))"
    else
      info "FALTA: $cmd"
      faltando="$faltando $cmd"
    fi
  done

  if [ -z "$faltando" ]; then
    info "todos os pré-requisitos presentes"
    return 0
  fi

  err "pré-requisitos faltando:$faltando"
  for cmd in $faltando; do
    info "$cmd -> $(prereq_hint "$os" "$cmd")"
  done
  info "instale, abra um novo terminal e rode de novo: bash install.sh"
  return 1
}
