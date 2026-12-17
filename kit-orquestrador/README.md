# kit-orquestrador

Arquitetura multiagente para Claude Code (orquestrador + executor + skill `auto-improve`) instalada na conta do usuário, valendo para todos os projetos. Também instala o mesmo protocolo para Codex e Gemini/Antigravity.

## Instalar em outro computador

```bash
git clone git@github.com:paulopreto/NeuroDream-Inception.git
cd NeuroDream-Inception/kit-orquestrador
./instalar.sh
orq status
```

Pré-requisitos: `claude` (Claude Code) logado na sua conta; `~/.local/bin` no `PATH`.

Por padrão, o instalador cria links simbólicos para os arquivos do kit. Assim, quando a skill `auto-improve` evolui (v4, v5…), a mudança fica no repositório: faça commit e push, e rode `git pull` nos outros computadores.

Opções: `./instalar.sh --copiar` (cópias independentes) e `./instalar.sh --remover` (desinstala; backups ficam como `*.bak-<data>`).

## Usar

| Comando | Orquestrador | Executor | Compactação | Esforço |
| --- | --- | --- | --- | --- |
| `orq deus` | Fable | Sonnet | 60% | max |
| `orq fable sonnet` | Fable | Sonnet | 40% | xhigh |
| `orq opus haiku` | Opus | Haiku | 40% | xhigh |
| `orq o s 60` | Opus | Sonnet | 60% | xhigh |
| `orq` | última combinação | | | |
| `orq status` | mostra a combinação e qual `executor.md` será usado | | | |
| `orq set fable haiku` | só salva, sem abrir | | | |

Argumentos depois de `--` vão direto para o `claude` (ex.: `orq deus -- -c` para continuar a última conversa).

A escolha fica salva em `~/.config/orquestrador/modelos.conf`, separada por computador.

## Como funciona

- `orquestrador` (`model: inherit`) roda como sessão principal (`claude --agent orquestrador`), porque subagente não cria subagentes. Ele decompõe, delega em paralelo, audita e exige correção.
- `executor` roda em Sonnet ou Haiku. O `orq` grava o modelo no `executor.md` do projeto, se existir, ou no global.
- O orquestrador pode subir um executor específico para `opus` pelo parâmetro `model` do Agent, por exemplo em redação científica.
- `auto-improve`: regras gerais que evoluem com os erros. Erros de cada projeto vão para `memoria/aprendizados.md` daquele projeto.
- Projeto com `.claude/agents/` próprio tem prioridade sobre os agentes globais.

## Outros LLMs

O instalador acrescenta o bloco `llms/protocolo.md` entre os marcadores `<!-- kit-orquestrador:inicio -->` e `<!-- kit-orquestrador:fim -->` em:

- `~/.codex/AGENTS.md` (Codex)
- `~/.gemini/GEMINI.md` (Gemini CLI / Antigravity)

O bloco é idempotente: rodar o instalador de novo substitui o bloco, não duplica. Ferramentas sem subagentes executam as subtarefas em sequência, com o mesmo loop EXECUTA → VERIFICA → CORRIGE.

## Arquivos

```
kit-orquestrador/
  instalar.sh
  orq
  claude/agents/orquestrador.md
  claude/agents/executor.md
  claude/skills/auto-improve/SKILL.md
  llms/protocolo.md
```
