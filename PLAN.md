# On-Air Status Line — Build Plan

A tracer-bullet plan: each phase is a working, installable plugin, and each one
adds a thin vertical slice rather than a horizontal layer.

## Concept

A privacy guard that **wraps** the user's existing Claude Code status line and
hides it entirely while the screen is being recorded or shared. Content-agnostic
(works with any status line), non-destructive, fully reversible.

## Architecture

- **The guard lives in `~/.claude/onair-statusline/`, not in the plugin.** This
  decouples "plugin installed" from "guard active," so uninstalling the plugin
  can never brick the status line.
- `/onair-setup` reads the current `statusLine`, backs it up (full settings
  snapshot + verbatim `original-statusline.json` + raw `inner-command`), copies
  `guard.sh` into the state dir, and repoints `statusLine.command` at it.
- `guard.sh` is zero-dependency: reads stdin, checks running processes, and
  replays the inner command verbatim via `sh -c`, forwarding stdin + env.
- `/onair-remove` restores `original-statusline.json` byte-for-byte and cleans up.

### Key safeguards

1. **No double-wrapping** — setup detects when `statusLine` already points at the
   guard and refreshes instead of re-wrapping.
2. **Fail-safe guard** — missing/unreadable state → prints nothing (blank, never
   an error). A broken status line never breaks a session.
3. **Order-independent cleanup** — guard runs from `~/.claude`, so "uninstall
   plugin then clean up" can't break anything.

## Detection design

- **Recording (reliable):** OBS, Screen Studio, native macOS `screencapture`,
  CleanShot, Loom — process presence.
- **Active sharing (precise):** helper processes that exist ONLY while sharing,
  e.g. Zoom's `CptHost`. Browser-based Meet/Teams sharing is not shell-detectable
  and is intentionally out of scope.

## Phases

### Phase 0 — Walking skeleton ✅ (this scaffold)
Installable single-plugin marketplace; `guard.sh` with a hardcoded detector set
(OBS, Screen Studio, screencapture, Zoom CptHost) that wraps the real status
line. `/onair-setup` + `/onair-remove` do the non-destructive wire-up and
restore. **Done when:** install → `/onair-setup` → the real status line vanishes
while OBS/Screen Studio runs and returns when idle → `/onair-remove` restores it
byte-for-byte.

### Phase 1 — Config-driven detector selection
`detectors.json` catalog; `/onair-setup` scans `/Applications`, shows what's
installed, lets the user pick which apps gate the line; guard reads the active
set from config. **Done when:** a Loom-only user gets a Loom-only guard.

### Phase 2 — Active-share precision
Add verified share-helper detectors so sharing is caught without blanking on
"app merely open." **Done when:** the line hides the instant a Zoom share starts
and returns when it ends, but stays visible while Zoom just sits open.

### Phase 3 — Polish & ship
Idempotent re-run, `jq`-missing guardrail in setup, README GIF, version pin,
tag `v1.0.0`. **Done when:** someone other than the author can install cold from
the README and it just works.

## Out of scope (for now)

- Windows / Linux (macOS-only detection approach).
- Browser-tab screen sharing (no shell-detectable signal).
