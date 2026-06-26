#!/bin/sh
# on-air-statusline — status line privacy guard
#
# Hides your Claude Code status line while the screen is being recorded or
# shared, then restores it (unchanged) the moment you stop.
#
# This script is COPIED to ~/.claude/onair-statusline/guard.sh by the
# /onair-setup skill, so it keeps working even if the plugin is uninstalled.
# Run /onair-remove to fully restore your original status line.
#
# Zero dependencies: reads stdin, checks running processes, and replays your
# original status line command verbatim. No jq, no network, no parsing.

input=$(cat)

STATE_DIR="${HOME}/.claude/onair-statusline"
INNER_FILE="${STATE_DIR}/inner-command"

# --- Are we recording or actively sharing? ----------------------------------
on_air=0

# Recorders that capture the screen the whole time they're running.
for proc in OBS "Screen Studio" screencapture; do
  if pgrep -x "$proc" >/dev/null 2>&1; then
    on_air=1
    break
  fi
done

# Active-share helper processes that exist ONLY while a share is live.
# (Zoom spawns "CptHost" during a screen share.) Expanded in a later phase.
if [ "$on_air" -eq 0 ]; then
  for proc in CptHost; do
    if pgrep -x "$proc" >/dev/null 2>&1; then
      on_air=1
      break
    fi
  done
fi

# On air: print nothing -> the status line disappears.
[ "$on_air" -eq 1 ] && exit 0

# --- Idle: replay the user's real status line, verbatim ---------------------
# The original command string is stored as-is in $INNER_FILE (no JSON parsing,
# no dependencies). We feed it the same stdin Claude Code gave us and pass its
# output straight through. If anything is missing, print nothing (safe).
if [ -s "$INNER_FILE" ]; then
  inner=$(cat "$INNER_FILE")
  printf '%s' "$input" | sh -c "$inner"
fi
exit 0
