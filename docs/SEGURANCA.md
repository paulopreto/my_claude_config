# Segurança

## O que o instalador toca

O instalador altera apenas os arquivos de configuração do Claude Code e das ferramentas listadas nos módulos de `modules/`. Antes de alterar um arquivo existente, grava uma cópia `*.bak-<data>` ao lado dele.

Lista completa de arquivos por módulo: não verificada neste checkout. Confira o script de cada módulo antes de rodar.

## O que NUNCA entra no repositório

- Tokens, chaves de API e credenciais de qualquer serviço.
- `token_pepper` e `config.toml` do ai-memory. São gerados em cada máquina.
- Bancos SQLite, logs de sessão e observações do ai-memory.
- Arquivos `.env` e `.claude/settings.local.json`.
- Qualquer conteúdo pessoal de conta, e-mail ou identificador de plano.

## Como conferir

1. Rode `./doctor.sh`. Ele é um checklist somente de leitura.
2. Revise `git status` e `git ls-files` antes de qualquer commit.
3. Procure por padrões de segredo no diff antes de enviar.

## Telemetria desligada

O bloco `env` do `settings.json` recebe:

- `DO_NOT_TRACK=1`
- `SUPERPOWERS_DISABLE_TELEMETRY` (valor exato usado no repositório: não verificado neste checkout; confira no bloco `env` do `settings.json` gerado)

## Skills rodam com permissões plenas

Aviso do skills CLI: skills rodam com as permissões plenas do agente. Uma skill pode ler arquivos, executar comandos e acessar a rede. Revise o código de cada skill antes de instalar ou atualizar. (Texto parafraseado; a redação oficial exata não foi verificada.)
