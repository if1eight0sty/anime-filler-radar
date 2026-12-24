# Anime Filler Radar

Real-time anime filler detector for Linux (MPRIS / `playerctl`) with desktop notifications, spoiler-free arc summaries, watch/skip verdicts, and an optional native status bar widget for [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (`illogical-impulse` / Quickshell `ii`).

## Features

- **Automatic MPRIS detection** across browsers (Chrome, Chromium, Firefox, Brave, Zen — Re:ANIME, HiAnime, Crunchyroll, etc.) and local players (`mpv`, `vlc`, etc.). Automatically ignores music players like Spotify/MPD.
- **Pure Filler & Mixed Canon/Filler alerts** via `notify-send` (completely silent on canon episodes, deduplicated per episode).
- **Spoiler-free arc summaries & Watch/Skip verdicts** (`Must-Watch Filler`, `Worth Watching`, `Optional`, `Safe to Skip`) from:
  1. Curated filler arc guide (`data/filler_arcs.json` — Naruto Shippuden, Naruto, One Piece, Bleach, Dragon Ball Z, Boruto)
  2. Automatic live episode synopses & ratings from **TVMaze** / **Kitsu** for any other anime
- **Next-canon skip calculator** (e.g., `Range: Ep 57–71 (15 eps) → Next Canon: Ep 72`).
- **Native Quickshell `ii` bar pill & hover card** built for [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (auto-hides when not watching anime).
- **7-day local cache** in `~/.cache/anime-filler-watch/` for instant lookups.

## Prerequisites

### Required (all Linux desktops)
- **Python 3.10+** with `requests` and `beautifulsoup4`
- **`playerctl`** (MPRIS media monitoring)
- **`libnotify`** (`notify-send`) + any desktop notification daemon (Quickshell `ii`, `dunst`, `mako`, `swaync`, KDE/GNOME built-in, etc.)
- **`systemd`** user session (for autostart)

Install on **Arch Linux**:
```bash
sudo pacman -S python playerctl libnotify python-requests python-beautifulsoup4
```

Install on **Debian / Ubuntu**:
```bash
sudo apt install python3 playerctl libnotify-bin python3-requests python3-bs4
```

Install on **Fedora**:
```bash
sudo dnf install python3 playerctl libnotify python3-requests python3-beautifulsoup4
```

### Optional
- **Status bar widget**: [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (`illogical-impulse` Quickshell `ii` setup at `~/.config/quickshell/ii`). On any other desktop (Waybar, KDE, GNOME, Sway, etc.), `./install.sh` skips the bar widget cleanly while keeping the daemon, notifications, and live `~/.cache/anime-filler-watch/state.json`.
- **Better browser URL detection**: `plasma-browser-integration` (optional — Chromium/Firefox MPRIS already works without it, though Plasma Browser Integration exposes the full streaming URL as well).

## Install

```bash
git clone git@github.com:if1eight0sty/anime-filler-radar.git ~/anime-filler-radar
cd ~/anime-filler-radar
./install.sh
```

### Restoring after `dots-hyprland` updates

[end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) syncs `~/.config/quickshell/ii`, which resets custom QML files. Restore the bar pill in one second after updating your dotfiles:

```bash
~/anime-filler-radar/install.sh --bar-only
```

### Daemon-only install (skip Quickshell widget)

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

## Android Phone Integration ([Omalauncher](https://github.com/SimonSchubert/omalauncher) + Lock-Screen Push)

The PC daemon runs a lightweight HTTP bridge on port `8765` (`/state.json`, `/health`, `/widget`).

### 1. Omalauncher Live Home-Screen Widget (OWL)

Run on your PC to see your exact Tailscale / LAN one-liner:
```bash
anime-filler-watch --show-url
```

Then run that one-liner inside **Omalauncher's terminal** on your phone (automatically pre-fills your PC's IP):
```bash
curl -s http://<YOUR-PC-IP>:8765/widget -o ~/.config/omalauncher/widgets/55-anime-filler.owl
owl-check 55-anime-filler.owl
```

Features on your phone:
- Live Omarchy-themed home-screen tile showing the current anime, episode, `FILLER`/`MIXED`/`CANON` status, and next-canon skip target.
- Native Android notification (`notify`) + haptic buzz whenever a new filler or mixed episode hits on your PC.
- Tap the tile to open a full tactical briefing screen (spoiler-free arc summary, watch/skip verdict, filler range, next canon episode, mute toggle, and AnimeFillerList link).

### 2. Optional: Instant Lock-Screen Pings (`ntfy`)

Omalauncher pauses widget polling when your phone screen is off. For instant pings even while your phone is locked in your pocket:
1. Install the free open-source **ntfy** app on Android and subscribe to a private topic name (e.g. `my-anime-radar-9482`).
2. Link your PC daemon in one command:
   ```bash
   anime-filler-watch --set-ntfy my-anime-radar-9482
   ```

## Uninstall

```bash
./uninstall.sh
```

## Credits

- Status bar indicator & popup widget styled for [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (`illogical-impulse` / Quickshell `ii`).
- Episode filler classification powered by [AnimeFillerList](https://www.animefillerlist.com/), with dynamic episode synopses & ratings from [TVMaze](https://www.tvmaze.com/) and [Kitsu](https://kitsu.app/).
