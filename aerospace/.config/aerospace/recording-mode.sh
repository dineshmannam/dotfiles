#!/bin/bash
# Apply or restore the AeroSpace recording look.
# Called from aerospace.toml when entering or leaving recording mode.
# AeroSpace has no runtime gaps command, so recording uses fullscreen
# with outer gaps removed. JankyBorders updates in place when invoked again.

set -eu
set -o pipefail

AEROSPACE="${AEROSPACE_BIN:-/opt/homebrew/bin/aerospace}"
BORDERS="${BORDERS_BIN:-/opt/homebrew/bin/borders}"

if [[ ! -x "$AEROSPACE" ]]; then
  AEROSPACE="$(command -v aerospace || true)"
fi
if [[ ! -x "$BORDERS" ]]; then
  BORDERS="$(command -v borders || true)"
fi

recording_workspaces=(REC1 REC2 REC3)

hide_borders() {
  if [[ -n "${BORDERS}" ]]; then
    "$BORDERS" width=0.0 active_color=0x00000000 inactive_color=0x00000000 >/dev/null 2>&1 || true
  fi
}

restore_borders() {
  if [[ -n "${BORDERS}" ]]; then
    "$BORDERS" active_color=0xff0a84ff inactive_color=0x00000000 width=8.0 >/dev/null 2>&1 || true
  fi
}

prepare_focused_workspace() {
  if [[ -z "${AEROSPACE}" ]]; then
    return 0
  fi
  "$AEROSPACE" layout --root accordion >/dev/null 2>&1 || true
  "$AEROSPACE" fullscreen on --no-outer-gaps >/dev/null 2>&1 || true
}

clear_recording_fullscreen() {
  local window_id
  if [[ -z "${AEROSPACE}" ]]; then
    return 0
  fi
  while IFS= read -r window_id; do
    [[ -n "$window_id" ]] || continue
    "$AEROSPACE" fullscreen off --window-id "$window_id" >/dev/null 2>&1 || true
  done < <("$AEROSPACE" list-windows --workspace "${recording_workspaces[@]}" --format '%{window-id}' 2>/dev/null || true)
}

case "${1:-}" in
  enter)
    hide_borders
    prepare_focused_workspace
    ;;
  exit)
    clear_recording_fullscreen
    restore_borders
    ;;
  *)
    echo "usage: recording-mode.sh enter|exit" >&2
    exit 1
    ;;
esac
