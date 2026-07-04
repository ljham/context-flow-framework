#!/usr/bin/env bash
# cff-feature.sh — Crea la infraestructura determinista de una feature:
#   worktree + branch + archivo de sesión + manifest + puntero ACTIVE.
# Todo lo mecánico (nombres, rutas, numeración) vive aquí, no en el LLM.
#
# Uso: cff-feature.sh <nombre-feature> [--no-worktree]
set -euo pipefail

PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"

if [[ $# -lt 1 ]]; then
  echo "Uso: cff-feature.sh <nombre-feature> [--no-worktree]" >&2
  exit 1
fi

RAW_NAME="$1"
NO_WORKTREE=0
[[ "${2:-}" == "--no-worktree" ]] && NO_WORKTREE=1

# ── Sanitizar nombre: minúsculas, espacios/underscores → guiones ─────────────
FEATURE="$(echo "$RAW_NAME" | tr '[:upper:]' '[:lower:]' | tr ' _' '--' | tr -cd 'a-z0-9-' )"
if [[ -z "$FEATURE" ]]; then
  echo "Nombre de feature inválido: '$RAW_NAME'" >&2
  exit 1
fi

BRANCH="feature/${FEATURE}"
WORKTREE_DIR=".trees/feature-${FEATURE}"

git rev-parse --git-dir > /dev/null 2>&1 || { echo "No es un repositorio git" >&2; exit 1; }

# ── Asegurar que el framework está instalado ANTES de crear el worktree ──────
bash "${PLUGIN_ROOT}/scripts/cff-install.sh" "$(pwd)" >/dev/null || true

# ── Crear worktree (o solo branch) ───────────────────────────────────────────
TARGET_ROOT="$(pwd)"
if [[ $NO_WORKTREE -eq 0 ]]; then
  if git worktree list | grep -q "feature-${FEATURE}"; then
    echo "worktree ya existe: ${WORKTREE_DIR}"
  else
    mkdir -p .trees
    git worktree add "$WORKTREE_DIR" -b "$BRANCH"
  fi
  TARGET_ROOT="$(pwd)/${WORKTREE_DIR}"
  # FIX v2: el worktree parte del estado commiteado — copiar el .claude/ runtime
  # (CLAUDE.md instalado y no commiteado no existiría dentro del worktree)
  mkdir -p "${TARGET_ROOT}/.claude/sessions" "${TARGET_ROOT}/.claude/doc"
  if [[ -f ".claude/CLAUDE.md" && ! -f "${TARGET_ROOT}/.claude/CLAUDE.md" ]]; then
    cp ".claude/CLAUDE.md" "${TARGET_ROOT}/.claude/CLAUDE.md"
  fi
else
  git checkout -b "$BRANCH" 2>/dev/null || git checkout "$BRANCH"
  mkdir -p .claude/sessions .claude/doc
fi

SESSIONS_DIR="${TARGET_ROOT}/.claude/sessions"
mkdir -p "$SESSIONS_DIR"

SESSION_FILE="${SESSIONS_DIR}/context_session_${FEATURE}.md"
MANIFEST_FILE="${SESSIONS_DIR}/manifest_${FEATURE}.json"
NOW="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

# ── Archivo de sesión (si no existe) ─────────────────────────────────────────
if [[ ! -f "$SESSION_FILE" ]]; then
  cat > "$SESSION_FILE" <<EOF
# Context Session: ${FEATURE}

**Creado:** ${NOW}
**Branch:** ${BRANCH}
**Fase actual:** planificacion

## Solicitud

(completar con la solicitud del usuario)

## Plan

- [ ] (el plan se consolida aquí tras la Fase 1)

## Progreso

## Notas de Subagentes
EOF
fi

# ── Manifest estructurado (fuente de verdad del estado) ──────────────────────
if [[ ! -f "$MANIFEST_FILE" ]]; then
  cat > "$MANIFEST_FILE" <<EOF
{
  "feature": "${FEATURE}",
  "type": "feature",
  "phase": "planificacion",
  "attempts": 0,
  "branch": "${BRANCH}",
  "worktree": "$([[ $NO_WORKTREE -eq 0 ]] && echo "${WORKTREE_DIR}" || echo null)",
  "test_command": null,
  "created": "${NOW}",
  "updated": "${NOW}"
}
EOF
fi

# ── Puntero ACTIVE (resuelve la ambigüedad de /work con múltiples features) ──
echo "$FEATURE" > "${SESSIONS_DIR}/ACTIVE"

echo "feature=${FEATURE}"
echo "branch=${BRANCH}"
[[ $NO_WORKTREE -eq 0 ]] && echo "worktree=${WORKTREE_DIR}"
echo "session=${SESSION_FILE}"
echo "manifest=${MANIFEST_FILE}"
