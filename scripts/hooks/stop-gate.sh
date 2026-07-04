#!/usr/bin/env bash
# Hook Stop: gate de calidad determinista.
# Si la feature activa está en fase "implementacion" y su manifest define
# "test_command", ejecuta los tests. Si fallan → exit 2 (Claude no puede
# terminar con tests rojos y recibe el output para corregir).
# Perfiles: CFF_PROFILE=minimal → no-op.
set -uo pipefail

PROFILE="${CFF_PROFILE:-standard}"
[[ "$PROFILE" == "minimal" ]] && exit 0

SESSIONS_DIR=".claude/sessions"
ACTIVE_FILE="${SESSIONS_DIR}/ACTIVE"
[[ -f "$ACTIVE_FILE" ]] || exit 0

FEATURE="$(head -1 "$ACTIVE_FILE" 2>/dev/null)"
[[ -z "$FEATURE" ]] && exit 0

MANIFEST="${SESSIONS_DIR}/manifest_${FEATURE}.json"
[[ -f "$MANIFEST" ]] || exit 0

PHASE="$(python3 -c '
import json, sys
try:
    print(json.load(open(sys.argv[1])).get("phase") or "")
except Exception:
    print("")' "$MANIFEST" 2>/dev/null)"

# Solo actúa en fase de implementación
[[ "$PHASE" != "implementacion" ]] && exit 0

TEST_CMD="$(python3 -c '
import json, sys
try:
    print(json.load(open(sys.argv[1])).get("test_command") or "")
except Exception:
    print("")' "$MANIFEST" 2>/dev/null)"
[[ -z "$TEST_CMD" ]] && exit 0

OUTPUT="$(bash -c "$TEST_CMD" 2>&1)"
STATUS=$?

if [[ $STATUS -ne 0 ]]; then
  echo "❌ Gate de calidad: los tests fallan (feature: ${FEATURE})." >&2
  echo "Comando: ${TEST_CMD}" >&2
  echo "--- Últimas líneas del output ---" >&2
  echo "$OUTPUT" | tail -30 >&2
  echo "Corrige los tests antes de terminar (regla de 3 intentos: documenta cada intento en la sesión)." >&2
  exit 2
fi

exit 0
