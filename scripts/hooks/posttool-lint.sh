#!/usr/bin/env bash
# Hook PostToolUse (Write|Edit): formatea/lintea el archivo tocado.
# Perfiles: CFF_PROFILE=minimal → no-op; standard (default) → auto-fix silencioso;
#           strict → además reporta errores de lint restantes (exit 2 los muestra a Claude).
set -uo pipefail

PROFILE="${CFF_PROFILE:-standard}"
[[ "$PROFILE" == "minimal" ]] && exit 0

# El input del hook llega como JSON por stdin
FILE_PATH="$(python3 -c 'import json,sys
try:
    d = json.load(sys.stdin)
    print(d.get("tool_input", {}).get("file_path", ""))
except Exception:
    print("")' 2>/dev/null)"

[[ -z "$FILE_PATH" || ! -f "$FILE_PATH" ]] && exit 0

LINT_ERRORS=""
case "$FILE_PATH" in
  *.py)
    if command -v ruff >/dev/null 2>&1; then
      ruff format --quiet "$FILE_PATH" 2>/dev/null || true
      ruff check --fix --quiet "$FILE_PATH" 2>/dev/null || true
      if [[ "$PROFILE" == "strict" ]]; then
        LINT_ERRORS="$(ruff check --quiet "$FILE_PATH" 2>&1 || true)"
      fi
    fi
    ;;
  *.js|*.jsx|*.ts|*.tsx|*.json|*.css|*.scss)
    if command -v prettier >/dev/null 2>&1; then
      prettier --write --log-level silent "$FILE_PATH" 2>/dev/null || true
    elif command -v npx >/dev/null 2>&1 && [[ -f "package.json" ]]; then
      npx --no-install prettier --write --log-level silent "$FILE_PATH" 2>/dev/null || true
    fi
    ;;
  *.go)
    command -v gofmt >/dev/null 2>&1 && gofmt -w "$FILE_PATH" 2>/dev/null || true
    ;;
  *.rs)
    command -v rustfmt >/dev/null 2>&1 && rustfmt "$FILE_PATH" 2>/dev/null || true
    ;;
esac

if [[ "$PROFILE" == "strict" && -n "$LINT_ERRORS" ]]; then
  echo "Lint pendiente en ${FILE_PATH}:" >&2
  echo "$LINT_ERRORS" >&2
  exit 2
fi

exit 0
