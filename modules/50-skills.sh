#!/usr/bin/env bash
# Módulo 50-skills: instala skills listadas em skills.txt.
# Formato de cada linha: origem | skill | commit
# Linhas vazias e iniciadas por # são ignoradas. A coluna commit registra a revisão revisada;
# se vazia, o módulo avisa (a instalação via npx não aceita pin de commit).

SKILLS_FILE="$REPO_DIR/skills.txt"

run_50_skills() {
  local origem skill commit linha falhas=""
  require_cmd npx || return 1
  [ -f "$SKILLS_FILE" ] || { err "arquivo ausente: $SKILLS_FILE"; return 1; }
  confirm "Instalar as skills de skills.txt (npx skills add, global, claude-code)?" || return 0

  # fd 3: evita que o npx consuma o restante do arquivo pelo stdin
  while IFS= read -r -u 3 linha || [ -n "$linha" ]; do
    linha="${linha%%#*}"
    case "$linha" in
      *[![:space:]]*) ;;
      *) continue ;;
    esac
    IFS='|' read -r origem skill commit <<EOF
$linha
EOF
    origem="${origem//[[:space:]]/}"
    skill="${skill//[[:space:]]/}"
    commit="${commit//[[:space:]]/}"
    if [ -z "$commit" ]; then
      warn "skill '$skill' ($origem): coluna commit vazia em skills.txt (revisão não registrada)"
    fi
    if ! run "skill $skill" env DO_NOT_TRACK=1 DISABLE_TELEMETRY=1 \
        npx --yes skills add "$origem" --skill "$skill" -g -a claude-code -y </dev/null; then
      warn "falha ao instalar a skill '$skill'"
      falhas="$falhas $skill"
    fi
  done 3< "$SKILLS_FILE"

  if [ -n "$falhas" ]; then
    err "skills com falha:$falhas"
    return 1
  fi
}
