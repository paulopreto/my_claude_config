# Verificação pós-instalação

Rode os itens na ordem. Cada um tem o resultado esperado.

## Checklist

1. Plugins

   ```bash
   claude plugin list
   ```

   Esperado: `superpowers@claude-plugins-official` aparece como desativado.

2. Skills

   ```bash
   ls ~/.claude/skills/find-skills ~/.claude/skills/humanizer ~/.claude/skills/impeccable
   ```

   Esperado: os três diretórios existem.

3. ai-memory

   ```bash
   ai-memory status
   ai-memory doctor
   ```

   Esperado: sem erros no status e captura confirmada nos agentes instalados.

4. graphify

   ```bash
   graphify --version
   ```

   Esperado: versão 0.9.93.

5. Modo Deus

   ```bash
   orq status
   ```

   Esperado: status do kit-orquestrador respondendo.

6. Statusline

   Abra o Claude Code. Esperado: a statusline aparece.

7. settings.json

   ```bash
   python3 -m json.tool ~/.claude/settings.json > /dev/null && echo OK
   grep -c '"ai-memory' ~/.claude/settings.json
   ```

   Esperado: `OK`. Depois, confira manualmente no arquivo que os hooks do ai-memory estão nos 9 eventos (comando de contagem automática: não verificado).

8. Conferência geral

   ```bash
   ./doctor.sh
   ```

## Teste de fluxo

1. Skill humanizer. Em uma sessão do Claude Code, envie um parágrafo com `/humanizer` e confira que a resposta reescreve o texto sem mudar o sentido.
2. Superpowers em projeto de teste. Crie um diretório vazio, abra o Claude Code nele e rode:

   ```bash
   claude plugin enable superpowers@claude-plugins-official --scope user
   ```

   Esperado: o comando termina sem erro e `claude plugin list` mostra o plugin ativo. Depois desative com `claude plugin disable superpowers@claude-plugins-official --scope user`.

## Status deste roteiro

Os comandos acima foram escritos a partir da especificação do repositório. Não verificado: execução em uma máquina limpa, macOS e Windows (WSL).
