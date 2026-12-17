# Memória

Este repositório usa o ai-memory 2.3.2 como memória entre agentes. Ele permite que Claude Code, Codex, Antigravity e Cursor compartilhem contexto de sessões anteriores.

## Como funciona

- Serviço `systemd --user`.
- Hooks registrados nos 9 eventos do Claude Code.
- `ai-memory status` mostra o estado do armazenamento.
- `ai-memory doctor` verifica a captura em cada agente.

`config.toml` e `token_pepper` não são copiados pelo repositório. Eles são gerados em cada máquina.

## Por que manter o ai-memory

Evidência do armazenamento atual nesta máquina:

- 158 páginas
- 277 sessões
- 91 296 observações
- Captura confirmada em Claude Code, Codex, Antigravity e Cursor, por `ai-memory doctor`

## Limites conhecidos

- open-code: 34 sessões locais, 0 capturadas. Nenhuma sessão desse agente foi capturada até agora.
- LLM de consolidação desligado. A consolidação automática por modelo não roda.

## Como remover, se não agregar valor

1. Faça backup: `ai-memory backup`.
2. Desinstale: `ai-memory uninstall`.

Os dados em `~/.local/share/ai-memory` não são removidos pelo desinstalador. Apague essa pasta só se quiser perder o histórico, e somente com o backup em mãos.

## Por que o Claude Mem foi rejeitado

O Claude Mem (thedotmack/claude-mem) não foi instalado. Motivos:

- Registra hooks nos mesmos 9 eventos do ai-memory.
- Sobe um serviço Bun com SQLite em `~/.claude-mem`.
- Usa um segundo agente, que gasta chamadas de modelo.
- Telemetria ligada por padrão.
- O README promove um token de criptomoeda de terceiros.
