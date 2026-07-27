#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=lib/render.sh
. "$SCRIPT_DIR/lib/render.sh"

DRY_RUN=0
CHECK_ONLY=0
EDITOR_KIND=""
CONFIG_ROOT="${XDG_CONFIG_HOME:-$HOME/.config}"

usage() {
  cat <<'EOF'
usage: install.sh [--editor vim|vscode] [--root PATH] [--dry-run] [--check]
EOF
}

write_file() {
  local path="$1"
  local body="$2"
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '=== %s ===\n%s\n' "$path" "$body"
    return 0
  fi
  mkdir -p -- "$(dirname -- "$path")"
  if [ -f "$path" ]; then
    cp -- "$path" "$path.bak"
  fi
  printf '%s\n' "$body" > "$path"
}

target_path() {
  case "$1" in
    vim) printf '%s/editor-defaults/indent.vim\n' "$CONFIG_ROOT" ;;
    vscode) printf '%s/Code/User/editor-defaults.json\n' "$CONFIG_ROOT" ;;
    *) return 1 ;;
  esac
}

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --check) CHECK_ONLY=1 ;;
    --editor) EDITOR_KIND="$2"; shift ;;
    --root) CONFIG_ROOT="$2"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'unknown option: %s\n' "$1" >&2; exit 2 ;;
  esac
  shift
done

if [ -z "$EDITOR_KIND" ]; then
  EDITOR_KIND=$(detect_editor "$CONFIG_ROOT")
fi

case "$EDITOR_KIND" in
  vim) BODY=$(render_vim 2 space) ;;
  vscode) BODY=$(render_vscode 2 space) ;;
  *) printf 'unsupported editor: %s\n' "$EDITOR_KIND" >&2; exit 2 ;;
esac

DEST=$(target_path "$EDITOR_KIND") || exit 2

if [ "$CHECK_ONLY" -eq 1 ]; then
  if [ -f "$DEST" ] && [ "$(cat "$DEST")" = "$BODY" ]; then
    printf 'up to date: %s\n' "$DEST"
    exit 0
  fi
  printf 'drifted: %s\n' "$DEST"
  exit 1
fi

write_file "$DEST" "$BODY"
printf 'wrote %s\n' "$DEST"
