# Skills

Skills instaladas pelo repositório. Todas ficam em `~/.claude/skills/<nome>`.

## Instaladas

| Nome | Origem | Como invocar | Caminho instalado | Status |
| --- | --- | --- | --- | --- |
| find-skills | vercel-labs/skills | Diga "ache uma skill para X" ou rode `npx skills find <termo>` | `~/.claude/skills/find-skills` | Já instalada |
| humanizer | blader/humanizer (MIT), v5.0.0 | `/humanizer` seguido do texto ou do arquivo | `~/.claude/skills/humanizer` | Instalada. Só Markdown, sem hooks. Auditada |
| impeccable | pbakaus/impeccable (Apache-2.0), v4.13.16 | `/impeccable init` e depois `/impeccable critique`, `/impeccable audit` ou `/impeccable polish <alvo>` | `~/.claude/skills/impeccable` | Instalada. Hook de design do repositório de origem não é instalado |

### Observações

- humanizer: reescreve texto com cara de IA sem mudar o sentido. Não executa código.
- impeccable: a skill baixa um binário dos GitHub Releases. O binário é verificado por SHA-256 contra `engine-checksums.txt`, que vem no pacote. A telemetria fica desligada com `DO_NOT_TRACK=1`.
- find-skills: serve para descobrir skills novas. Instalar uma skill nova é uma ação separada e deve ser revisada.

## Plugin Superpowers (instalado, desativado)

| Nome | Origem | Como ativar | Como desativar | Status |
| --- | --- | --- | --- | --- |
| superpowers | obra/superpowers (MIT), plugin oficial `superpowers@claude-plugins-official` v7.0.2 | `claude plugin enable superpowers@claude-plugins-official --scope user` | `claude plugin disable superpowers@claude-plugins-official --scope user` | Instalado no escopo user e desativado |

Componentes quando ativo: 15 skills e 1 hook de SessionStart, que não gera custo de modelo. O custo sempre ligado é de cerca de 848 tokens por sessão. Ative apenas quando precisar.

## Não incluídos

Estes itens não são instalados por este repositório.

| Item | Motivo |
| --- | --- |
| hf-cli | Fora do escopo deste repositório. Não instalado. |
| google-agents-cli (7 skills) | Fora do escopo deste repositório. Não instalado. |
| 14 skills caveman* | Fora do escopo deste repositório. Não instalado. |
| 6 skills de engenharia do pacote caveman: investigate-first, lean-build, migration, safe-refactor, surgical-patch, verify-and-stop | Fora do escopo deste repositório. Não instalado. |
| Claude Mem (thedotmack/claude-mem) | Rejeitado. Ver [MEMORIA.md](MEMORIA.md#por-que-o-claude-mem-foi-rejeitado) |

Observação: skills de outras origens que já estejam presentes em uma máquina não são gerenciadas por este repositório.
