#!/usr/bin/env bash
# Hook SubagentStop: registra en la sesión activa que un subagente terminó.
# Reemplaza el hook TTS de v1 (pico2wave/paplay, específico de Linux).
set -uo pipefail

SESSIONS_DIR=".claude/sessions"
ACTIVE_FILE="${SESSIONS_DIR}/ACTIVE"

[[ -f "$ACTIVE_FILE" ]] || exit 0
FEATURE="$(cat "$ACTIVE_FILE" 2>/dev/null | head -1)"
[[ -z "$FEATURE" ]] && exit 0

SESSION_FILE="${SESSIONS_DIR}/context_session_${FEATURE}.md"
[[ -f "$SESSION_FILE" ]] || exit 0

NOW="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
echo "- [${NOW}] Subagente completó su tarea (registrado por hook)" >> "$SESSION_FILE"
exit 0
