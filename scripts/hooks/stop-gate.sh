#!/usr/bin/env bash
# Hook Stop: gate de calidad determinista + circuit breaker de 3 intentos.
# Si la feature activa está en fase "implementacion" y su manifest define
# "test_command", ejecuta los tests:
#   - Tests verdes  → resetea "attempts" a 0 y permite terminar (exit 0).
#   - Tests rojos   → incrementa "attempts" en el manifest y bloquea (exit 2):
#     Claude recibe el output y debe corregir (regla de 3 intentos).
#   - 3er fallo     → bloquea UNA última vez con la instrucción de ESCALAR
#     al usuario con diagnóstico (rules/error-handling.md), no de seguir.
#   - 4º en adelante → abre el circuito (exit 0): permite terminar para que
#     la escalación llegue al usuario. NUNCA un loop infinito de bloqueos.
# El contador vive en manifest_{feature}.json y solo lo administra este hook.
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

MANIFEST_DATA="$(python3 - "$MANIFEST" <<'PY' 2>/dev/null
import json, sys
try:
    m = json.load(open(sys.argv[1]))
except Exception:
    m = {}
print(m.get("phase") or "")
print(m.get("test_command") or "")
print(m.get("attempts") or 0)
PY
)"
PHASE="$(sed -n 1p <<<"$MANIFEST_DATA")"
TEST_CMD="$(sed -n 2p <<<"$MANIFEST_DATA")"
ATTEMPTS="$(sed -n 3p <<<"$MANIFEST_DATA")"

# Solo actúa en fase de implementación y con test_command definido
[[ "$PHASE" != "implementacion" ]] && exit 0
[[ -z "$TEST_CMD" ]] && exit 0

set_attempts() {
  python3 - "$MANIFEST" "$1" <<'PY' 2>/dev/null
import json, sys
from datetime import datetime, timezone
path, val = sys.argv[1], int(sys.argv[2])
try:
    m = json.load(open(path))
except Exception:
    raise SystemExit(0)
m["attempts"] = val
m["updated"] = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
with open(path, "w") as f:
    json.dump(m, f, indent=2, ensure_ascii=False)
    f.write("\n")
PY
}

OUTPUT="$(bash -c "$TEST_CMD" 2>&1)"
STATUS=$?

if [[ $STATUS -eq 0 ]]; then
  # Tests verdes: cerrar el circuito
  [[ "$ATTEMPTS" != "0" ]] && set_attempts 0
  exit 0
fi

NEW_ATTEMPTS=$((ATTEMPTS + 1))
set_attempts "$NEW_ATTEMPTS"

if [[ $NEW_ATTEMPTS -lt 3 ]]; then
  echo "❌ Gate de calidad: los tests fallan (feature: ${FEATURE}) — intento ${NEW_ATTEMPTS}/3." >&2
  echo "Comando: ${TEST_CMD}" >&2
  echo "--- Últimas líneas del output ---" >&2
  echo "$OUTPUT" | tail -30 >&2
  echo "Corrige los tests antes de terminar y documenta el intento en la sesión de contexto." >&2
  exit 2
fi

if [[ $NEW_ATTEMPTS -eq 3 ]]; then
  echo "🛑 Circuit breaker: 3er intento fallido consecutivo (feature: ${FEATURE})." >&2
  echo "NO sigas intentando corregir. Haz exactamente esto y termina:" >&2
  echo "1. Escribe la escalación diagnóstica al usuario siguiendo rules/error-handling.md del plugin" >&2
  echo "   (los 3 intentos con su error, hipótesis de causa raíz, preguntas concretas y opciones)." >&2
  echo "2. Documenta el error log en la sesión de contexto de la feature." >&2
  echo "--- Últimas líneas del output de tests ---" >&2
  echo "$OUTPUT" | tail -20 >&2
  exit 2
fi

# 4º fallo o más: circuito abierto — permitir terminar para que la escalación
# llegue al usuario (el contador queda en el manifest como evidencia).
echo "⚠️ Gate de calidad en circuito abierto (${NEW_ATTEMPTS} fallos consecutivos, feature: ${FEATURE}). Se permite terminar para escalar al usuario." >&2
exit 0
