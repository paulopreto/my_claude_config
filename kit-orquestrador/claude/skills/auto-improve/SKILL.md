---
name: auto-improve
description: Regras evolutivas do sistema multiagente (orquestrador + executor). Leia antes de iniciar qualquer tarefa. Atualize (incrementando a versão) quando um novo padrão de erro ou otimização for descoberto em memoria/aprendizados.md.
---

# auto-improve — v3

Última atualização: 2026-11-19

## Protocolo

1. **Antes de qualquer tarefa**: leia `memoria/aprendizados.md` do projeto e as regras abaixo. Regras do `CLAUDE.md`/`AGENTS.md` do projeto têm prioridade.
2. **Durante a tarefa**: aplique todas as regras vigentes.
3. **Após erro ou retrabalho**: registre a causa raiz em `memoria/aprendizados.md`. Se o arquivo não existir, crie com o modelo abaixo.
4. **Ao descobrir padrão novo e geral** (vale para qualquer projeto): adicione ou ajuste a regra abaixo, incremente a versão e a data e registre no histórico. Padrão específico de um projeto vai no `CLAUDE.md` do projeto, não aqui.
5. Não duplique regras. Remova regras erradas, registrando o motivo no histórico.
6. Esta skill fica no kit versionado (`kit-orquestrador/`). Depois de alterá-la, lembre o usuário de fazer commit e push para sincronizar com os outros computadores.

## Regras vigentes

1. Toda subtarefa precisa de critério de aceite verificável antes de começar.
2. Verifique com comando real (teste, lint, build, validação); não declare sucesso sem evidência.
3. Corrija a causa raiz, não o sintoma.
4. Dois executores nunca editam o mesmo arquivo em paralelo; cada prompt lista os arquivos permitidos.
5. Matemática só com renderizador ou pacote confirmado. Em HTML, procure `katex`/`mathjax` antes; sem renderizador, use Unicode, `<sub>` e `<sup>`. Em LaTeX, antes de usar macro nova, procure no preâmbulo o pacote que a define (ex.: `\mathbb` exige `amssymb`) e confirme com build.
6. Texto com limite de páginas: orce o acréscimo em palavras antes de escrever (~400 palavras por página em 12 pt, entrelinha 1,5) e meça no PDF contra uma linha de base compilada do mesmo snapshot (cópias no scratchpad se outro executor edita em paralelo). Nunca compare com build antigo nem confie só em `wc -w`.
7. Escopo de redação: "melhorar a escrita" não autoriza acrescentar compromissos, ineditismo, pontos de decisão ou promessas não pedidos. Acrescente só o solicitado, em tom de hipótese; para reverter, parta do HEAD com substituições exatas e liste toda iniciativa própria como ponto a decidir.

## Modelo de `memoria/aprendizados.md`

```
# Aprendizados

### AAAA-MM-DD — <tarefa curta>
- Sintoma: <o que falhou>
- Causa raiz: <por que falhou>
- Correção: <o que resolveu>
- Regra preventiva: <como evitar> (promovida à skill? sim/não, versão)
```

## Histórico de versões

- **v1** (2026-11-18) — versão inicial.
- **v2** (2026-11-18) — matemática só com renderizador/pacote; orçamento em palavras + medição no PDF.
- **v3** (2026-11-18) — escopo de redação sem compromissos não solicitados.
- **v3 (kit)** (2026-11-19) — versão global: regras específicas do projeto Mira movidas para o `CLAUDE.md` do projeto; regra 4 (arquivos exclusivos por executor) explicitada.
