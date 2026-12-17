#!/usr/bin/env bash
# Módulo 30-graphify: graphify (pacote PyPI graphifyy), instalado como ferramenta uv.
# Sem --project por padrão: instala no nível do usuário.

GRAPHIFY_VERSION="${GRAPHIFY_VERSION:-0.9.93}"

run_30_graphify() {
  require_cmd uv || return 1
  confirm "Instalar graphifyy==$GRAPHIFY_VERSION e configurar para Claude Code?" || return 0
  run "uv tool install graphifyy==$GRAPHIFY_VERSION" uv tool install "graphifyy==$GRAPHIFY_VERSION" || return 1
  run "graphify install --platform claude" graphify install --platform claude || return 1
}
