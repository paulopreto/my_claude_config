# my_claude_config

Repositório privado para recriar o Claude Code configurado em qualquer computador novo, com um comando.

O repositório guarda scripts, módulos e documentação. Não guarda segredos, chaves, tokens nem configurações geradas por máquina (veja [docs/SEGURANCA.md](docs/SEGURANCA.md)).

## Documentação

- [docs/SKILLS.md](docs/SKILLS.md): skills instaladas, forma de uso, caminhos e itens não incluídos.
- [docs/MEMORIA.md](docs/MEMORIA.md): por que o ai-memory fica, limites conhecidos e como remover.
- [docs/SEGURANCA.md](docs/SEGURANCA.md): o que o instalador altera, o que nunca entra no repositório e telemetria.
- [docs/VERIFICACAO.md](docs/VERIFICACAO.md): checklist pós-instalação.

## Pré-requisitos

- Linux, macOS ou Windows (PowerShell 5.1+ ou 7, com Git for Windows para o kit e a statusline).
- Git.
- Acesso à internet para baixar ferramentas e plugins.
- Claude Code instalado (verificação pelo módulo `10-prereqs`: não verificado neste checkout).

## Início rápido

Primeiro, simule sem alterar nada:

```bash
git clone <URL-do-repositório-privado> my_claude_config
cd my_claude_config
./install.sh --dry-run
```

Se a simulação estiver como esperado, rode de verdade:

```bash
./install.sh
```

Flags disponíveis:

- `--dry-run`: mostra o que seria feito, sem alterar arquivos.
- `--only <módulos>`: roda apenas os módulos informados.
- `--skip <módulos>`: pula os módulos informados.
- `--yes`: não pergunta confirmação.

Os módulos ficam em `modules/`, numerados de `10-prereqs` a `80-settings`. Não há perfis nomeados definidos neste checkout; a escolha de módulos é feita com `--only` e `--skip`.

Para conferir o resultado depois da instalação, rode `./doctor.sh`. Ele é um checklist somente de leitura. O roteiro completo está em [docs/VERIFICACAO.md](docs/VERIFICACAO.md).

## Como atualizar

```bash
cd my_claude_config
git pull
./install.sh --dry-run
./install.sh
```

Rodar o instalador de novo é o caminho de atualização. Ele reaplica os módulos sobre a máquina atual.

## Como remover

Cada módulo tem o seu desfazer. Antes de alterar um arquivo existente, o instalador grava uma cópia de segurança com o sufixo `*.bak-<data>`, por exemplo `settings.json.bak-2026-12-17`. Para voltar a um estado anterior, restaure o `.bak-<data>` correspondente.

Os desfazeres específicos de cada módulo não estão documentados aqui neste checkout (não verificado). Antes de remover um componente, consulte o `README` ou o script do respectivo módulo em `modules/`.

Dados de memória (ai-memory) ficam fora do repositório e não são apagados pelo desfazer do módulo. Veja [docs/MEMORIA.md](docs/MEMORIA.md).

## Segurança

Nunca entram no repositório: tokens, chaves de API, `token_pepper`, `config.toml` do ai-memory, bancos SQLite, logs de sessão e qualquer arquivo com credenciais. Esses itens são gerados em cada máquina.

Para conferir, rode `./doctor.sh` e revise `git status` e `git ls-files` antes de cada `git push` (o push em si é feito manualmente pelo dono).

Detalhes em [docs/SEGURANCA.md](docs/SEGURANCA.md).

## Windows

No PowerShell, dentro da pasta do repositório:

```powershell
pwsh -File .\install.ps1 -DryRun     # mostra o que faria
pwsh -File .\install.ps1             # pergunta antes de cada módulo
pwsh -File .\install.ps1 -Yes -Only settings
```

Os mesmos módulos do `install.sh` (`-Only` e `-Skip` aceitam `prereqs`, `ai-memory`, `graphify`, `kit`, `skills`, `plugins`, `statusline`, `settings`). Diferenças:

- O kit de modo Deus e a statusline são bash: precisam do **Git for Windows** (Git Bash) no PATH.
- O ai-memory não cria serviço no Windows. Suba o servidor manualmente com `ai-memory serve --transport http`; o instalador avisa.
- Nada de sistema é instalado sozinho: o módulo `prereqs` mostra o comando `winget` para o que faltar.

Testes: `pwsh -File tests\run.ps1` (usa HOME temporário, não toca no seu).

## Pendências antes de confiar nesta configuração

- A revisão do ai-memory (`032ec2fc`, ai-memory-cli 2.3.2) é o último commit com essa versão; não consegui provar que é o commit exato do binário instalado na máquina de origem.
- A statusline está fixada em `943d502`, a `main` que já inclui o trecho de conta e plano (`SL_NOACCOUNT`).
- As skills não aceitam pin no `npx skills add`; a coluna commit em `skills.txt` é só registro.
- Não testado em macOS: o instalador bash só foi checado estaticamente para bash 3.2.
- Windows: testado só com PowerShell 7.7 em Linux (dry-run, settings, statusline, kit, skills, graphify, plugins em HOME temporário). Não testado no Windows de verdade nem no PowerShell 5.1; ai-memory não foi compilado nos testes.
