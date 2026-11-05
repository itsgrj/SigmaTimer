# Sigma Timer

A countdown timer for the macOS menu bar, drawn in the SigmaFlow design kit
(see [SIGMAFLOW-DESIGN.md](SIGMAFLOW-DESIGN.md)).

- Click the menu bar icon, drag the ruler, type minutes or pick a preset, and press Return.
- A small floating card shows the time left. Drag it anywhere; hover to reveal its X.
- **⌃⌥T** starts a timer, pauses or resumes it, and puts away one that has finished.
- Settings: three presets, alarm sound and volume, auto-mute after 5 seconds,
  compact or expanded menu bar icon, open at login.

Requires macOS 26 and Swift 6.2.

## Build

| Command        | What it does                                                   |
| -------------- | -------------------------------------------------------------- |
| `make run`     | Debug build, bundled and signed under `~/Library/Caches`, then launched |
| `make install` | Release build copied to `/Applications` and launched           |
| `make test`    | Runs the unit tests                                            |
| `make clean`   | Removes build output                                           |

Install to `/Applications` before switching on **Open at login**; a login item points at
the copy of the app that registered it.

Signing uses a "Developer ID Application" or "SigmaFlow Dev" identity when one is in the
keychain, so permission grants survive rebuilds; otherwise it signs ad hoc.

## Snapshots

`SigmaTimer --snapshot-dir DIR` renders the widget states, the menu bar window and the
settings window to PNGs in `DIR`, then quits.
