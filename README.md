# On-Air Status Line

A privacy guard for your [Claude Code](https://claude.com/claude-code) status line.

When your screen is being **recorded or shared**, it hides your status line
entirely — so the cost, token counts, file paths, or anything else you keep
there never end up on camera. The moment you stop, your status line comes back
exactly as it was.

It works by **wrapping** whatever status line you already have, so it doesn't
matter what's in it — a big shell script, a one-line `echo`, or a compiled
binary. On-Air just decides whether to show it.

> Status: **Phase 0 (walking skeleton).** Detects OBS, Screen Studio, native
> macOS screen recording, and Zoom screen-share, with a hardcoded list. Config
> UI and more detectors are coming. macOS only for now.

## How it works

Your `statusLine` setting is repointed at a small guard script. On every refresh
the guard asks: *is the screen being captured right now?*

- **Yes** → it prints nothing → the status line disappears.
- **No** → it runs your real status line command, unchanged, and passes the
  output straight through.

The guard is installed to `~/.claude/onair-statusline/` (not inside the plugin),
so it keeps working even if the plugin is uninstalled, and your original status
line is backed up there for a clean restore.

## Install

```bash
claude plugin marketplace add ryanwelcher/onair-statusline
claude plugin install onair-statusline@onair-statusline
```

Then, inside Claude Code:

```
/onair-setup
```

This backs up your current status line, installs the guard, and wires it in.
Restart the session (or wait for the next refresh) and you're protected.

## Remove

Restore your original status line **byte-for-byte**, then optionally drop the plugin:

```
/onair-remove
```
```bash
claude plugin uninstall onair-statusline
```

> Always run `/onair-remove` **before** uninstalling the plugin. If you uninstall
> first, the guard keeps working from `~/.claude/onair-statusline/` (your status
> line isn't broken) — reinstall the plugin and run `/onair-remove` to finish the
> restore, or restore manually from the `original-statusline.json` backup.

## What it detects (Phase 0)

| Tool | How |
| --- | --- |
| OBS | process running |
| Screen Studio | process running |
| macOS screen recording (Cmd+Shift+5 / QuickTime) | `screencapture` process |
| Zoom screen share | `CptHost` helper (exists only while sharing) |

Detection is conservative and precise: app-based recorders count while running;
Zoom only counts while a share is actually live, not just while Zoom is open.

## License

GPL-2.0-only. See [LICENSE](./LICENSE).
