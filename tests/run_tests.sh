#!/usr/bin/env bash
set -euo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
FAILURES=0

check() {
  local label="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    printf 'ok   %s\n' "$label"
  else
    printf 'FAIL %s\n' "$label"
    FAILURES=$((FAILURES + 1))
  fi
}

check "install syntax" bash -n "$ROOT/install.sh"
check "render syntax" bash -n "$ROOT/lib/render.sh"
check "cli syntax" bash -n "$ROOT/bin/editor-defaults"

# shellcheck source=../lib/render.sh
. "$ROOT/lib/render.sh"

vim_out=$(render_vim 4 space)
case "$vim_out" in
  *"set shiftwidth=4"*) printf 'ok   vim indent\n' ;;
  *) printf 'FAIL vim indent\n'; FAILURES=$((FAILURES + 1)) ;;
esac

case "$vim_out" in
  *"set expandtab"*) printf 'ok   vim expandtab\n' ;;
  *) printf 'FAIL vim expandtab\n'; FAILURES=$((FAILURES + 1)) ;;
esac

tab_out=$(render_vim 4 tab)
case "$tab_out" in
  *"set noexpandtab"*) printf 'ok   vim tab style\n' ;;
  *) printf 'FAIL vim tab style\n'; FAILURES=$((FAILURES + 1)) ;;
esac

case "$(render_vscode 4 tab)" in
  *'"editor.insertSpaces": false'*) printf 'ok   vscode tab style\n' ;;
  *) printf 'FAIL vscode tab style\n'; FAILURES=$((FAILURES + 1)) ;;
esac

json_out=$(render_vscode 2 space)
printf '%s' "$json_out" | python3 -m json.tool >/dev/null
printf 'ok   vscode json\n'

python3 - "$ROOT/config/defaults.toml" <<'PY'
import sys
import tomllib

with open(sys.argv[1], "rb") as handle:
    data = tomllib.load(handle)
assert data["core"]["indent_size"] == 2
assert data["overrides"]["python"]["indent_size"] == 4
PY
printf 'ok   defaults toml\n'

if [ "$FAILURES" -ne 0 ]; then
  printf '%d check(s) failed\n' "$FAILURES"
  exit 1
fi
printf 'all checks passed\n'
