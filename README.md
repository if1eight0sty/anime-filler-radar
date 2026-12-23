# Anime Filler Radar

Real-time anime filler detector for Linux (MPRIS / `playerctl`) with desktop notifications, spoiler-free arc summaries, watch/skip verdicts, and a native Quickshell (`illogical-impulse` / `ii`) status bar widget.

## Features

- **Automatic MPRIS detection** across browsers (Chrome, Firefox, Brave, Zen — Re:ANIME, HiAnime, Crunchyroll, etc.) and local players (`mpv`, `vlc`, etc.). Ignores music players like Spotify/MPD.
- **Pure Filler & Mixed Canon/Filler alerts** via `notify-send` (silent on canon episodes, deduplicated per episode).
- **Spoiler-free arc summaries & Watch/Skip verdicts** (`Must-Watch Filler`, `Worth Watching`, `Optional`, `Safe to Skip`) from:
  1. Curated arc guide (`data/filler_arcs.json` — Naruto Shippuden, Naruto, One Piece, Bleach, Dragon Ball Z, Boruto)
  2. Automatic live episode synopses & ratings from TVMaze / Kitsu for any other anime
- **Next-canon skip calculator** (e.g., `Range: Ep 57–71 (15 eps) → Next Canon: Ep 72`).
- **Native Quickshell `ii` bar pill & hover card** (auto-hides when not watching anime).
- **7-day local cache** in `~/.cache/anime-filler-watch/` for instant lookups.

## Requirements (Arch Linux)

```bash
sudo pacman -S python playerctl libnotify python-requests python-beautifulsoup4
```

## Install (on this PC or another PC)

```bash
./install.sh
```

Works on **any** Linux desktop:
- If `~/.config/quickshell/ii` is present, it installs & wires the Quickshell bar widget automatically.
- On other desktops (KDE, GNOME, Waybar, Sway, etc.), it skips Quickshell cleanly and runs the daemon + desktop notifications + `~/.cache/anime-filler-watch/state.json`.

### Restoring after `dots-hyprland` updates

`dots-hyprland` syncs `~/.config/quickshell/ii`, which resets QML files. Restore the bar widget in one second with:

```bash
./install.sh --bar-only
```

### Daemon-only install (no Quickshell edits)

```bash
./install.sh --skip-bar
```

## Quick Test Commands

```bash
anime-filler-watch --test "Naruto: Shippuden - Episode 57" --notify   # Worth Considering (Twelve Guardian Ninja)
anime-filler-watch --test "Naruto: Shippuden - Episode 349" --notify  # Must-Watch Filler ★ (Kakashi Anbu)
anime-filler-watch --test "Naruto: Shippuden - Episode 223" --notify  # Safe to Skip (Boat arc)
anime-filler-watch --test "One Piece - Episode 196" --notify          # Must-Watch Filler ★ (G-8)
```

## Uninstall

```bash
./uninstall.sh
```
