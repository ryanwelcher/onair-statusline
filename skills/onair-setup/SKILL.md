---
name: onair-setup
description: |
  Install or refresh the On-Air Status Line guard. Wraps the user's existing
  Claude Code status line so it is hidden while screen recording or sharing,
  and restored when idle. Non-destructive and fully reversible. Use when the
  user asks to set up, install, enable, or configure On-Air Status Line / the
  status line privacy guard.
---

# /onair-setup — Install the On-Air Status Line guard

Wire the guard into the user's status line **without destroying** their existing
setup. Everything is backed up so `/onair-remove` can restore it byte-for-byte.

The guard lives in `~/.claude/onair-statusline/` (NOT in the plugin dir) so it
keeps working even if the plugin is later uninstalled.

## Definitions

- `STATE_DIR` = `~/.claude/onair-statusline`
- `SETTINGS`  = `~/.claude/settings.json`
- `GUARD_SRC` = `${CLAUDE_PLUGIN_ROOT}/scripts/guard.sh`
- `GUARD_DST` = `$STATE_DIR/guard.sh`

## Steps

### 1. Create the state directory
```sh
mkdir -p ~/.claude/onair-statusline
```

### 2. Read the current settings and detect the existing status line
Read `$SETTINGS`. Determine the current `statusLine` object (it may be absent).

**Double-wrap guard (important):** If the current `statusLine.command` already
points at `…/onair-statusline/guard.sh`, the guard is already installed. In that
case DO NOT capture it as the inner command (that would wrap the wrapper). Just
re-copy `guard.sh` (step 5) to refresh it, tell the user it's already set up, and
stop.

### 3. Back up the original
- Copy the entire settings file to a timestamped snapshot:
  ```sh
  cp ~/.claude/settings.json ~/.claude/onair-statusline/settings.backup.$(date +%Y%m%d-%H%M%S).json
  ```
- Save the original `statusLine` object verbatim to
  `$STATE_DIR/original-statusline.json`. If there was **no** status line, write
  the literal string `"none"` to that file instead.

### 4. Record the inner command
Write the original `statusLine.command` string **exactly as-is** to
`$STATE_DIR/inner-command` (a plain text file, no JSON, no quoting changes). The
guard replays this verbatim. If there was no existing status line, create an
empty `inner-command` file (the guard will simply show nothing when idle until
the user adds their own line and re-runs setup).

### 5. Install the guard script
```sh
cp "${CLAUDE_PLUGIN_ROOT}/scripts/guard.sh" ~/.claude/onair-statusline/guard.sh
chmod +x ~/.claude/onair-statusline/guard.sh
```

### 6. Repoint the status line
Set `statusLine` in `$SETTINGS` to:
```json
"statusLine": {
  "type": "command",
  "command": "sh /Users/<you>/.claude/onair-statusline/guard.sh"
}
```
Use the absolute home path (expand `$HOME`). Preserve any sibling `statusLine`
fields (e.g. `padding`) that were present in the original. Edit the JSON
carefully — prefer `jq` if available, otherwise a precise Read+Edit. Keep the
file valid JSON.

### 7. Confirm
Tell the user:
- The guard is installed and their original status line is backed up in
  `~/.claude/onair-statusline/`.
- It takes effect on the next status line refresh (restart the session if needed).
- Recording apps detected in this version: **OBS, Screen Studio, native macOS
  screen recording, and Zoom screen-share**.
- To remove it and restore the original exactly, run **`/onair-remove`** (do this
  BEFORE `claude plugin uninstall onair-statusline`).

## Notes
- Never edit the user's real status line script; it is only referenced, not modified.
- If `jq` is missing and you must hand-edit JSON, double-check the result parses.
