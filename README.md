<div align="center">

# dotfiles

### My Mac, reproducible in one command.

**One `./setup.sh` turns a fresh macOS install into my desk:** Homebrew
and every app, a zsh that starts fast, Ghostty, a StableBar menu bar,
and [KiwiDesk](https://github.com/KiwiCanopy/KiwiDesk) tiling it all,
linked into place with GNU Stow.

<br>

![macOS](https://img.shields.io/badge/macOS-Apple_silicon-000000?logo=apple&logoColor=white)
![zsh](https://img.shields.io/badge/shell-zsh-4EAA25?logo=gnubash&logoColor=white)
![StableBar](https://img.shields.io/badge/bar-StableBar-B38ED9)
![Lua](https://img.shields.io/badge/Lua-5.5-2C2D72?logo=lua&logoColor=white)
![Stow](https://img.shields.io/badge/linked_with-GNU_Stow-564AB6)
[![License MIT](https://img.shields.io/badge/License-MIT-8DB354)](LICENSE)

<img src="assets/bars.png" width="900"
  alt="SketchyBar across the top with system readouts and the playing track, KiwiDesk's Space Bar and App Bar below it">

</div>

## Quick start

You need the Xcode Command Line Tools (they bring `git`):

```bash
xcode-select --install
```

Then clone and run the setup:

```bash
git clone https://github.com/hajiboy95/dotfiles.git ~/dotfiles
cd ~/dotfiles
./setup.sh
```

The repo has to live at `~/dotfiles`; the setup scripts look for it
there. Every step checks before it acts, so running `./setup.sh` again
is safe: it installs what is missing and re-links what moved.

## What the setup does

`setup.sh` runs `scripts/setup/` in order:

| Step | Script | Does |
|---|---|---|
| 1 | `01-xcode.sh` | Checks for the Command Line Tools and stops with a hint if they are missing |
| 2 | `02-uv-python.sh` | Installs [uv](https://github.com/astral-sh/uv) and the notebook-cleaning tool |
| 3 | `03-homebrew.sh` | Installs Homebrew, then everything in the `Brewfile` |
| 4 | `04-sketchybar.sh` | Builds SbarLua, for the archived SketchyBar config |
| 5 | `05-macos-settings.sh` | Mission Control and Spaces defaults (group windows by app, Spaces across displays) |
| 6 | `06-dotfiles.sh` | Installs the pre-commit hooks and links everything into `$HOME` with `stow --restow` |

## What's inside

### StableBar: the menu bar

[StableBar](https://github.com/Seb-GRAF/StableBar) replaces the macOS
menu bar; `.config/stablebar/config.json` is the bar, in pills that
show only what earns the space:

- **App menus** behind the Apple logo, which slide out on hover.
- **CPU, GPU and RAM** in one widget; click it for live graphs.
  Orange above 60 %, red above 80 %.
- **Network** up/down, **Spotify** (cover, progress, volume and
  prev/play/next in its popup), **Tailscale** (connect, disconnect,
  pick an exit node), a **pomodoro timer**, Bluetooth devices,
  battery, volume, the **next calendar event** shortly before it
  starts, and the clock.
- **It follows KiwiDesk's look.** `scripts/follow-kiwidesk.py` runs
  as a hidden stream widget: at start, and on every
  `kiwidesk watch look_change`, it maps the look's KiwiShelf colours,
  font, shape (one strip or a pill per group, roundness, margins,
  border, Liquid Glass) onto StableBar's tokens as a session edit,
  and writes Ghostty's colours.

Colour carries state: the accent means on or playing, plain text is
information, dimmed is off, and orange/red needs attention.

The SketchyBar config it replaced stays in `.config/sketchybar/` for
reference; SketchyBar itself is no longer installed or running.

### KiwiDesk

[KiwiDesk](https://github.com/KiwiCanopy/KiwiDesk) is the tiling
window manager that lays out every window, with its own Space Bar and
App Bar styled to match the menu bar. Its settings live in its Settings
window; `.config/KiwiDesk/init.lua` is a comments-only template for
optional Lua.

### Shell

- **zsh** (`.zshrc`, `.zshenv`, `.zprofile`) with completions cached
  for a day and NVM loaded lazily (`.env_power.zsh`), so a new shell
  opens fast and `node` is still there when you call it. `.zprofile`
  holds the PATH, so Homebrew stays ahead of macOS's own tools.
- [Starship](https://starship.rs) prompt, `eza` for `ls`, `bat` for
  `cat`, `zoxide`, `fzf` and `direnv`.
- **Ghostty** (`.config/ghostty`): a quick terminal on
  <kbd>⌥T</kbd>, slight transparency, Solarized Osaka Night. StableBar's look sync
  writes the KiwiDesk look's background and accent to
  `kiwidesk-colors` (git-ignored), which the config includes last;
  remove that include to keep Ghostty's own theme.

### Odds and ends

- **Clean notebooks in git**: a global filter (`.gitattributes` +
  `.gitconfig`) strips outputs and metadata from every `.ipynb` as it
  is committed, using nbconvert from the `notebook_cleaning` uv
  project.
- **pre-commit** with ShellCheck, Ruff, StyLua, luacheck and the
  standard hygiene hooks, including private-key detection.

## Keeping it current

**The Brewfile.** After installing or removing apps, regenerate it from
the repo root:

```bash
brew bundle dump --force
```

**StableBar after a change.** Check, then reload:

```bash
/Applications/StableBar.app/Contents/MacOS/StableBar --validate
/Applications/StableBar.app/Contents/MacOS/StableBar --reload
```

Two settings stay as they are: `bar.inlineHoverControls` is `false`
(inline hover controls crash StableBar 0.23.0), and widgets and
fields carry `"transition": "none"` (the rolling text clips numbers).

## After setup

A few things the scripts can't do for you:

- **Accessibility and Calendars.** Allow StableBar under System
  Settings ▸ Privacy & Security: Accessibility for the app menus,
  Calendars for the next event. The Spotify volume slider and
  controls use AppleScript and need Automation permission for
  Spotify, which macOS asks for on first use. Turn on StableBar's
  "Open at Login" in its settings.
- **Optimized Battery Charging.** If you use a charge limiter such as
  Battery Toolkit, turn it off so the two don't fight: System
  Settings ▸ Battery ▸ ⓘ next to Battery Health.
- **Log out once,** so the Spaces setting takes effect.

## License

[MIT](LICENSE)
