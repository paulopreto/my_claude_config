#!/usr/bin/env bash
# Instala o kit-orquestrador na conta do usuário (vale para todos os projetos).
#
#   ./instalar.sh            instala com links simbólicos (edições voltam para o kit/git)
#   ./instalar.sh --copiar   instala com cópias (não sincroniza pelo git)
#   ./instalar.sh --remover  remove o que o kit instalou e os blocos nos outros LLMs
#
# O que instala:
#   ~/.claude/agents/orquestrador.md, ~/.claude/agents/executor.md
#   ~/.claude/skills/auto-improve/
#   ~/.local/bin/orq
#   bloco do protocolo em ~/.codex/AGENTS.md e ~/.gemini/GEMINI.md (se as pastas existirem)

set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODO="link"
case "${1:-}" in
  --copiar) MODO="copia" ;;
  --remover) MODO="remover" ;;
  "") ;;
  *) echo "Opção inválida: $1" >&2; exit 1 ;;
esac

DATA="$(date +%Y%m%d-%H%M%S)"
INICIO="<!-- kit-orquestrador:inicio -->"
FIM="<!-- kit-orquestrador:fim -->"

backup() {
  # Guarda arquivo/pasta real (não link) antes de substituir.
  local alvo="$1"
  if [[ -e "$alvo" && ! -L "$alvo" ]]; then
    mv "$alvo" "$alvo.bak-$DATA"
    echo "  backup: $alvo.bak-$DATA"
  elif [[ -L "$alvo" ]]; then
    rm "$alvo"
  fi
}

instala() {
  local origem="$1" alvo="$2"
  mkdir -p "$(dirname "$alvo")"
  backup "$alvo"
  if [[ "$MODO" == "link" ]]; then ln -s "$origem" "$alvo"; else cp -r "$origem" "$alvo"; fi
  echo "  ok: $alvo"
}

remove_bloco() {
  local arq="$1"
  [[ -f "$arq" ]] || return 0
  if grep -qF "$INICIO" "$arq"; then
    sed -i "\|$INICIO|,\|$FIM|d" "$arq"
    echo "  bloco removido: $arq"
  fi
}

instala_bloco() {
  local arq="$1"
  mkdir -p "$(dirname "$arq")"
  [[ -f "$arq" ]] && cp "$arq" "$arq.bak-$DATA"
  remove_bloco "$arq"
  [[ -f "$arq" ]] && sed -i -e ':a' -e '/^\n*$/{$d;N;ba' -e '}' "$arq"
  { echo ""; echo "$INICIO"; cat "$KIT/llms/protocolo.md"; echo "$FIM"; } >> "$arq"
  echo "  bloco instalado: $arq"
}

ALVOS=(
  "$KIT/claude/agents/orquestrador.md|$HOME/.claude/agents/orquestrador.md"
  "$KIT/claude/agents/executor.md|$HOME/.claude/agents/executor.md"
  "$KIT/claude/skills/auto-improve|$HOME/.claude/skills/auto-improve"
  "$KIT/orq|$HOME/.local/bin/orq"
)

if [[ "$MODO" == "remover" ]]; then
  echo "Removendo kit-orquestrador:"
  for par in "${ALVOS[@]}"; do
    alvo="${par#*|}"
    if [[ -L "$alvo" || -e "$alvo" ]]; then rm -rf "$alvo"; echo "  removido: $alvo"; fi
  done
  remove_bloco "$HOME/.codex/AGENTS.md"
  remove_bloco "$HOME/.gemini/GEMINI.md"
  exit 0
fi

chmod +x "$KIT/orq"
echo "Claude Code (modo: $MODO):"
for par in "${ALVOS[@]}"; do instala "${par%%|*}" "${par#*|}"; done

echo "Outros LLMs:"
[[ -d "$HOME/.codex" ]]  && instala_bloco "$HOME/.codex/AGENTS.md"  || echo "  ~/.codex não existe — pulei Codex"
[[ -d "$HOME/.gemini" ]] && instala_bloco "$HOME/.gemini/GEMINI.md" || echo "  ~/.gemini não existe — pulei Gemini/Antigravity"

command -v claude >/dev/null || echo "Aviso: 'claude' não está no PATH."
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) echo "Aviso: adicione ~/.local/bin ao PATH para usar 'orq'." ;; esac

echo
echo "Pronto. Teste: orq status   |   abrir: orq deus"
