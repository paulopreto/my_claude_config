## Protocolo orquestrador + executor (kit-orquestrador)

Vale para qualquer LLM de linha de comando (Codex, Gemini, Antigravity e outros) nesta conta.

1. **Antes de qualquer tarefa**: leia o `AGENTS.md`/`CLAUDE.md`/`GEMINI.md` do projeto e `memoria/aprendizados.md` (se existir). Regras do projeto têm prioridade.
2. **Orquestrar**: decomponha o pedido em subtarefas atômicas, cada uma com arquivos exatos e critério de aceite verificável. Se a ferramenta tiver subagentes, delegue subtarefas independentes em paralelo (nunca dois no mesmo arquivo); se não tiver, execute uma de cada vez.
3. **Loop fechado por subtarefa**: EXECUTA → VERIFICA (teste, lint, build, validação real) → CORRIGE → repete até o critério passar. Após 3 ciclos sem progresso, pare e relate o bloqueio.
4. **Auditar** cada resultado contra o critério antes de declarar sucesso. Sem evidência, sem sucesso.
5. **Aprender**: erro ou retrabalho → registre em `memoria/aprendizados.md` (data, tarefa, sintoma, causa raiz, correção, regra preventiva).
6. **Escopo**: faça só o que foi pedido. Iniciativas extras viram pontos a decidir no relatório final.
7. **Regras gerais vigentes**: matemática em HTML só com KaTeX/MathJax ou Unicode/`<sub>`/`<sup>`; em LaTeX, confirme o pacote de cada macro nova; texto com limite de páginas é medido no PDF, não por contagem de palavras; "melhorar a escrita" não autoriza novos compromissos ou promessas.
8. **Relatório final**: o que foi feito, verificações com comando e resultado, pendências, decisões para o usuário.
