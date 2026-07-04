#!/usr/bin/env bash
# cff-install.sh — Instala el framework en el proyecto actual (idempotente).
# Uso: cff-install.sh [directorio-destino]   (default: directorio actual)
set -euo pipefail

PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
TARGET_DIR="${1:-$(pwd)}"

cd "$TARGET_DIR"

if [[ -f ".claude/CLAUDE.md" ]]; then
  echo "framework ya instalado (.claude/CLAUDE.md existe)"
  exit 0
fi

mkdir -p .claude
cp "${PLUGIN_ROOT}/templates/CLAUDE.template.md" .claude/CLAUDE.md
echo "✅ Framework context-flow instalado en este proyecto (.claude/CLAUDE.md)"
