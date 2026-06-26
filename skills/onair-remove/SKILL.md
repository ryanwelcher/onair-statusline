---
name: onair-remove
description: |
  Remove the On-Air Status Line guard and restore the user's original Claude
  Code status line exactly as it was before setup. Use when the user asks to
  remove, uninstall, disable, or undo On-Air Status Line / the status line
  privacy guard, or before uninstalling the plugin.
---

# /onair-remove — Restore the original status line

Reverse `/onair-setup` byte-for-byte and clean up. After this, the user can
safely `claude plugin uninstall onair-statusline`.

## Definitions

- `STATE_DIR` = `~/.claude/onair-statusline`
- `SETTINGS`  = `~/.claude/settings.json`

## Steps

### 1. Check state
If `$STATE_DIR` does not exist, tell the user the guard isn't installed and stop.

### 2. Restore the original status line
Read `$STATE_DIR/original-statusline.json`:
- If it contains a `statusLine` object → write that object back into `$SETTINGS`
  as `statusLine`, replacing the guard.
- If it contains the literal string `"none"` → remove the `statusLine` key from
  `$SETTINGS` entirely (the user had no status line before setup).

Edit carefully — prefer `jq`, otherwise a precise Read+Edit. Keep `$SETTINGS`
valid JSON.

### 3. Sanity check
Confirm `$SETTINGS` no longer references `onair-statusline/guard.sh` and that the
restored `statusLine` matches the backup. If anything looks off, point the user
at the timestamped `settings.backup.*.json` snapshots in `$STATE_DIR` as a
fallback and DO NOT delete them yet.

### 4. Clean up
Once the restore is verified, remove the state directory:
```sh
rm -rf ~/.claude/onair-statusline
```
(If you are unsure the restore succeeded, keep the directory so the backups
survive, and tell the user where they are.)

### 5. Confirm
Tell the user:
- Their original status line is restored (takes effect on next refresh / restart).
- They can now run `claude plugin uninstall onair-statusline` if they want the
  plugin gone too.
