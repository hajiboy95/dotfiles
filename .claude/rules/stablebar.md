---
paths:
  - ".config/stablebar/**"
---

# StableBar

Canonical for the menu bar (AGENTS.md §3 indexes it). StableBar
0.23.0 runs from `/Applications/StableBar.app` and reads
`~/.config/stablebar/config.json`, a stow link into this repo.

## Settings that guard against StableBar bugs

- **Keep `bar.inlineHoverControls` false.** Inline hover controls
  crash 0.23.0.
- **Give every widget and `field` `"transition": "none"`.** The
  rolling text measures with one font and draws with another, so a
  number clips to "1…".
- **Give an SF Symbol next to a number a fixed `width`.** A wide
  symbol (`cpu`) draws wider than it measures and pushes the number
  into truncation.
- **Keep `defaults.borderWidth` and `groupDefaults.borderWidth` 0 in
  the file.** The look sync sets the pill border live.
- **Map `System` to `system`.** A font name is case-sensitive.

## Changing the bar

- Check, then reload: `StableBar --validate`, then `StableBar
  --reload`. After a change, look for a new
  `~/Library/Logs/DiagnosticReports/StableBar-*.ips`.
- **The look sync is a session edit, never `--persist`.** It sets
  `tokens`, `bar` and `groupDefaults` through `--batch` at start and
  on each `look_change`. A colour, font or shape that follows the
  look goes through a token or `follow-kiwidesk.py`, not a literal in
  `config.json`.
- Run one look watcher. `follow-kiwidesk.py --stream` replaces the
  previous one through its pidfile; never start a second
  `kiwidesk watch look_change` for the bar by hand.
- Scripts are tracked; `packages/` (store installs) is not.
