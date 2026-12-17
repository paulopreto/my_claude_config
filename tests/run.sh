#!/usr/bin/env bash
# tests/run.sh — testes de fumaça. Sem rede. Não toca o HOME real (usa HOME temporário).
# Update Date: 2026-12-17
set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/doctor_checks.sh
. "$REPO/lib/doctor_checks.sh"

N_PASS=0
N_FAIL=0
ok() { N_PASS=$((N_PASS + 1)); echo "PASS $1"; }
ko() { N_FAIL=$((N_FAIL + 1)); echo "FAIL $1${2:+ — $2}"; }
warn() { echo "AVISO $1"; }

# Lista de arquivos do repositório (rastreados + não ignorados) para snapshots.
tree_snapshot() { # tree_snapshot <dir>
  find "$1" -mindepth 1 -path "$1/.git" -prune -o -print 2>/dev/null | LC_ALL=C sort
}

# Remove apenas o que este teste criou, sem rm -rf.
cleanup_tmp() { # cleanup_tmp <dir>
  [ -d "$1" ] && find "$1" -depth -delete 2>/dev/null
}

echo "== tests/run.sh: $REPO =="

# 1. bash -n em todos os .sh do repositório
sh_fail=""
n_sh=0
while IFS= read -r f; do
  n_sh=$((n_sh + 1))
  bash -n "$REPO/$f" 2>/dev/null || sh_fail="$sh_fail $f"
done < <(cd "$REPO" && LC_ALL=C git ls-files -co --exclude-standard -- '*.sh' 2>/dev/null)
if [ -z "$sh_fail" ]; then
  ok "bash -n em $n_sh script(s) .sh"
else
  ko "bash -n" "erro de sintaxe em:$sh_fail"
fi

# 2. install.sh dry-run em HOME temporário
if [ ! -f "$REPO/install.sh" ]; then
  warn "install.sh ainda não existe; testes de dry-run pulados"
else
  T_INST="$(mktemp -d)"
  before_home="$(tree_snapshot "$T_INST")"
  before_repo="$(cd "$REPO" && git status --porcelain 2>/dev/null)"

  out1="$(cd "$REPO" && AI_MEMORY_REV=${AI_MEMORY_REV:-DRYRUN-PLACEHOLDER} SL_REV=${SL_REV:-DRYRUN-PLACEHOLDER} HOME="$T_INST" bash install.sh --dry-run --yes 2>&1)"
  rc1=$?
  out2="$(cd "$REPO" && AI_MEMORY_REV=${AI_MEMORY_REV:-DRYRUN-PLACEHOLDER} SL_REV=${SL_REV:-DRYRUN-PLACEHOLDER} HOME="$T_INST" bash install.sh --dry-run --yes 2>&1)"
  rc2=$?

  if [ "$rc1" -eq 0 ] && [ "$rc2" -eq 0 ]; then
    ok "install.sh --dry-run --yes sai com 0"
  else
    ko "install.sh --dry-run --yes" "rc=$rc1 / $rc2"
  fi

  if [ "$(tree_snapshot "$T_INST")" = "$before_home" ]; then
    ok "dry-run não criou nada no HOME temporário"
  else
    ko "dry-run não criou nada no HOME temporário" "HOME temporário foi alterado"
  fi

  if [ "$(cd "$REPO" && git status --porcelain 2>/dev/null)" = "$before_repo" ]; then
    ok "dry-run não alterou o repositório"
  else
    ko "dry-run não alterou o repositório" "git status mudou"
  fi

  if [ "$out1" = "$out2" ]; then
    ok "dry-run é determinístico (duas execuções com mesma saída)"
  else
    ko "dry-run determinístico" "saídas diferentes entre execuções"
  fi
  cleanup_tmp "$T_INST"
fi

# 3. doctor.sh roda com HOME temporário e imprime resumo (FAIL de instalação é aceito)
T_DOC="$(mktemp -d)"
doc_out="$(HOME="$T_DOC" bash "$REPO/doctor.sh" 2>&1)"
doc_rc=$?
if printf '%s\n' "$doc_out" | grep -q 'syntax error'; then
  ko "doctor.sh sem erro de sintaxe" "$(printf '%s\n' "$doc_out" | grep 'syntax error' | head -n1)"
elif [ "$doc_rc" -ne 0 ] && [ "$doc_rc" -ne 1 ]; then
  ko "doctor.sh termina com código 0 ou 1" "rc=$doc_rc"
elif printf '%s\n' "$doc_out" | grep -q '^RESUMO:'; then
  ok "doctor.sh roda com HOME temporário (rc=$doc_rc) e imprime RESUMO"
else
  ko "doctor.sh imprime RESUMO" "linha de resumo ausente"
fi
cleanup_tmp "$T_DOC"

# 4. varredura de segredos (mesma lista do doctor)
secret_hits="$(secret_scan "$REPO")"
if [ -z "$secret_hits" ]; then
  ok "varredura de segredos no repositório"
else
  ko "varredura de segredos no repositório" "$(printf '%s\n' "$secret_hits" | head -n3 | tr '\n' ' ')"
fi

echo "RESUMO tests: $N_PASS PASS, $N_FAIL FAIL"
[ "$N_FAIL" -eq 0 ] && exit 0
exit 1
