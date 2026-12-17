#!/usr/bin/env bash
# lib/doctor_checks.sh — funções compartilhadas de verificação (somente leitura).
# Usado por doctor.sh e tests/run.sh. Não altera nada.
# Update Date: 2026-12-17

# secret_scan <repo_dir>
# Imprime cada ocorrência suspeita (caminho:linha:trecho). Saída vazia = limpo.
# Ignora docs/, *.md e os próprios scripts de verificação.
secret_scan() {
  local repo="$1"
  local email_re='[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
  local f
  (
    cd "$repo" || exit 0
    LC_ALL=C git ls-files -co --exclude-standard 2>/dev/null | while IFS= read -r f; do
      case "$f" in
        docs/*|*.md|doctor.sh|tests/run.sh|lib/doctor_checks.sh) continue ;;
      esac
      [ -f "$f" ] || continue
      LC_ALL=C grep -IEin \
        -e 'token_pepper|api_key|password' \
        -e "$email_re" \
        -e '/home/preto' -- "$f" 2>/dev/null | cut -c1-200
    done
  )
}
