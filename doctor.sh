#!/usr/bin/env bash
# doctor.sh — checklist SOMENTE LEITURA do ambiente Claude Code + ai-memory + graphify.
# Nunca altera nada. Imprime PASS/FAIL/AVISO por item.
# Código de saída: 0 se nenhum FAIL; 1 se algum FAIL. (AVISO não derruba o código.)
# Update Date: 2026-12-17
set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/doctor_checks.sh
. "$REPO/lib/doctor_checks.sh"

CLAUDE_HOME="${HOME}/.claude"
SETTINGS="$CLAUDE_HOME/settings.json"
N_PASS=0
N_FAIL=0
N_AVISO=0

report() { # report <PASS|FAIL|AVISO> <item> [detalhe]
  case "$1" in
    PASS) N_PASS=$((N_PASS + 1)) ;;
    FAIL) N_FAIL=$((N_FAIL + 1)) ;;
    AVISO) N_AVISO=$((N_AVISO + 1)) ;;
  esac
  if [ -n "${3:-}" ]; then
    printf '%-6s %s — %s\n' "$1" "$2" "$3"
  else
    printf '%-6s %s\n' "$1" "$2"
  fi
}

have() { command -v "$1" >/dev/null 2>&1; }

run_timeout() { # run_timeout <segundos> <cmd...>
  local t="$1"
  shift
  if have timeout; then
    timeout "$t" "$@"
  else
    "$@"
  fi
}

echo "== doctor: $REPO (HOME=$HOME) =="

# 1. superpowers desativado (linha Status com ✘ / disabled em 'claude plugin list')
if ! have claude; then
  report FAIL "superpowers desativado" "comando 'claude' ausente; não foi possível verificar"
else
  plist="$(run_timeout 30 claude plugin list 2>/dev/null)"
  block="$(printf '%s\n' "$plist" | grep -i -A6 'superpowers' || true)"
  if [ -z "$block" ]; then
    report FAIL "superpowers desativado" "plugin superpowers não aparece em 'claude plugin list'"
  elif printf '%s\n' "$block" | grep -qiE 'disabled|✘'; then
    report PASS "superpowers desativado"
  else
    report FAIL "superpowers desativado" "superpowers aparece sem status disabled/✘"
  fi
fi

# 2. skills obrigatórias (pasta ou link; -e segue link e falha se quebrado)
for s in find-skills humanizer impeccable; do
  if [ -e "$CLAUDE_HOME/skills/$s" ]; then
    report PASS "skill $s existe"
  else
    report FAIL "skill $s existe" "ausente em $CLAUDE_HOME/skills/$s"
  fi
done

# 3. settings.json válido e 9 hooks do ai-memory
if [ ! -f "$SETTINGS" ]; then
  report FAIL "settings.json é JSON válido" "arquivo ausente: $SETTINGS"
  report FAIL "9 hooks do ai-memory" "settings.json ausente"
elif ! jq -e . "$SETTINGS" >/dev/null 2>&1; then
  report FAIL "settings.json é JSON válido" "jq não conseguiu parsear $SETTINGS"
  report FAIL "9 hooks do ai-memory" "settings.json inválido"
else
  report PASS "settings.json é JSON válido"
  n_hooks="$(jq '[.hooks // {} | to_entries[] | .value[]? | (.hooks // [])[]?
                  | select((.command // "") | contains("ai-memory hook"))] | length' "$SETTINGS")"
  events="$(jq -r '[.hooks // {} | to_entries[] | select(any(.value[]?; (.hooks // [])[]?
                  | (.command // "") | contains("ai-memory hook"))) | .key] | join(", ")' "$SETTINGS")"
  if [ "${n_hooks:-0}" -eq 9 ]; then
    report PASS "9 hooks do ai-memory" "eventos: ${events:-nenhum}"
  else
    report FAIL "9 hooks do ai-memory" "encontrados ${n_hooks:-0}; eventos: ${events:-nenhum}"
  fi
fi

# 4. statusLine presente
if [ -f "$SETTINGS" ] && jq -e '.statusLine' "$SETTINGS" >/dev/null 2>&1; then
  report PASS "statusLine presente"
else
  report FAIL "statusLine presente" "ausente em settings.json"
fi

# 5. env.DO_NOT_TRACK=1
if [ -f "$SETTINGS" ] && jq -e '(.env.DO_NOT_TRACK == "1") or (.env.DO_NOT_TRACK == 1)' "$SETTINGS" >/dev/null 2>&1; then
  report PASS "env DO_NOT_TRACK=1"
else
  report FAIL "env DO_NOT_TRACK=1" "ausente ou diferente de 1 em settings.json"
fi

# 6. ai-memory status (AVISO: serviço pode não estar rodando)
if ! have ai-memory; then
  report AVISO "ai-memory status responde" "comando ai-memory ausente"
elif run_timeout 15 ai-memory status >/dev/null 2>&1; then
  report PASS "ai-memory status responde"
else
  report AVISO "ai-memory status responde" "serviço não respondeu (pode não estar rodando)"
fi

# 7. graphify --version responde
if ! have graphify; then
  report FAIL "graphify --version responde" "comando graphify ausente"
elif run_timeout 15 graphify --version >/dev/null 2>&1; then
  report PASS "graphify --version responde"
else
  report FAIL "graphify --version responde" "comando retornou erro"
fi

# 8. orq status (AVISO se ausente)
if ! have orq; then
  report AVISO "orq status responde" "comando orq ausente no PATH"
elif run_timeout 15 orq status >/dev/null 2>&1; then
  report PASS "orq status responde"
else
  report AVISO "orq status responde" "orq status retornou erro"
fi

# 9. varredura de segredos no repositório
secret_hits="$(secret_scan "$REPO")"
if [ -z "$secret_hits" ]; then
  report PASS "varredura de segredos no repositório"
else
  n_secret="$(printf '%s\n' "$secret_hits" | wc -l)"
  report FAIL "varredura de segredos no repositório" "$n_secret ocorrência(s):"
  printf '%s\n' "$secret_hits" | sed 's/^/       /'
fi

# 10. arquivos da lista de exclusão não podem existir dentro do repositório
excl_hits="$(find "$REPO" -path "$REPO/.git" -prune -o \( \
    -name '.credentials.json' -o -name 'history.jsonl' -o -name 'projects' \
    -o -name 'sessions' -o -name 'shell-snapshots' -o -name 'backups' \
    -o -name 'settings.json.bak-*' -o -name 'config.toml' \) -print 2>/dev/null)"
if [ -z "$excl_hits" ]; then
  report PASS "nenhum arquivo da lista de exclusão no repositório"
else
  report FAIL "nenhum arquivo da lista de exclusão no repositório" "encontrado(s):"
  printf '%s\n' "$excl_hits" | sed 's/^/       /'
fi

# 11. bash -n em todos os scripts .sh do repositório
sh_fail=""
n_sh=0
while IFS= read -r f; do
  n_sh=$((n_sh + 1))
  bash -n "$REPO/$f" 2>/dev/null || sh_fail="$sh_fail $f"
done < <(cd "$REPO" && LC_ALL=C git ls-files -co --exclude-standard -- '*.sh' 2>/dev/null)
if [ -z "$sh_fail" ]; then
  report PASS "bash -n nos scripts .sh" "$n_sh script(s) verificado(s)"
else
  report FAIL "bash -n nos scripts .sh" "erro de sintaxe em:$sh_fail"
fi

echo "RESUMO: $N_PASS PASS, $N_FAIL FAIL, $N_AVISO AVISO"
[ "$N_FAIL" -eq 0 ] && exit 0
exit 1
