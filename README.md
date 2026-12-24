# anime-filler-radar

I got tired of realizing 15 minutes into an episode that I was watching filler, or pausing every few episodes to google whether an arc is actually worth sitting through.

This is a small background daemon for Linux that watches whatever is playing via MPRIS (`playerctl`), checks if it's filler, and pops up a notification when you hit a **Pure Filler** or **Mixed Canon/Filler** episode. Canon episodes stay quiet. It also tells you what happens in that filler range (spoiler-free), whether people usually recommend watching or skipping it, and which episode canon picks back up on.

If you use [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (`illogical-impulse` / Quickshell `ii`), it also adds a small pill to your top bar with a hover card. And if you use [Omalauncher](https://github.com/SimonSchubert/omalauncher) on Android, there's an OWL home-screen widget that mirrors your PC and pings your phone too.

## How it works

- Listens to `playerctl --follow` across browsers (Chrome, Firefox, Brave, Zen on Re:ANIME, HiAnime, Crunchyroll, etc.) and local video players (`mpv`, `vlc`). Music players like Spotify and MPD are ignored.
- Looks up filler status on [AnimeFillerList](https://www.animefillerlist.com/) and caches each show locally for 7 days in `~/.cache/anime-filler-watch/` so episode switches are instant.
- Pulls spoiler-free arc notes and watch/skip verdicts from `data/filler_arcs.json` for major filler-heavy shows (Naruto, Naruto Shippuden, One Piece, Bleach, DBZ, Boruto), and falls back to live episode synopses and ratings from [TVMaze](https://www.tvmaze.com/) / [Kitsu](https://kitsu.app/) for everything else.
- Writes live playback status to `~/.cache/anime-filler-watch/state.json` and exposes it on port `8765` for the phone widget.

## Requirements

You'll need Python 3.10+, `playerctl`, `notify-send` (`libnotify`), `requests`, `beautifulsoup4`, and a systemd user session.

Arch:
```bash
sudo pacman -S python playerctl libnotify python-requests python-beautifulsoup4
```

Debian / Ubuntu:
```bash
sudo apt install python3 playerctl libnotify-bin python3-requests python3-bs4
```

Fedora:
```bash
sudo dnf install python3 playerctl libnotify python3-requests python3-beautifulsoup4
```

Optional stuff:
- **Top bar widget:** requires [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (`~/.config/quickshell/ii`). If you're on Waybar, KDE, GNOME, Sway, etc., the installer just skips the bar widget and everything else still works.
- **Better browser URL matching:** `plasma-browser-integration` helps expose the full streaming URL, though normal Chrome/Firefox MPRIS already works fine without it.

## Setup

```bash
git clone git@github.com:if1eight0sty/anime-filler-radar.git ~/anime-filler-radar
cd ~/anime-filler-radar
./install.sh
```

Want just the daemon and notifications without touching Quickshell?
```bash
./install.sh --skip-bar
```

### After updating `dots-hyprland`

`dots-hyprland` syncs `~/.config/quickshell/ii` cleanly on updates, which wipes custom QML files. Just run this after updating your dots to put the bar widget back:

```bash
~/anime-filler-radar/install.sh --bar-only
```

## Testing it out

You don't need to wait until you actually hit a filler episode to try it:

```bash
anime-filler-watch --test "Naruto: Shippuden - Episode 57" --notify   # Twelve Guardian Ninja (Worth Considering)
anime-filler-watch --test "Naruto: Shippuden - Episode 349" --notify  # Kakashi's Anbu Arc (Must-Watch)
anime-filler-watch --test "Naruto: Shippuden - Episode 223" --notify  # Boat filler (Safe to Skip)
anime-filler-watch --test "One Piece - Episode 196" --notify          # G-8 Arc (Must-Watch)
```

## Android widget ([Omalauncher](https://github.com/SimonSchubert/omalauncher))

The daemon serves a tiny HTTP endpoint on port `8765` (`/state.json`, `/health`, and `/widget`).

1. On your PC, print the install command with your local/Tailscale IP:
   ```bash
   anime-filler-watch --show-url
   ```
2. On your phone inside Omalauncher's terminal, pull the widget (it auto-fills your PC's IP):
   ```bash
   cd ~/.config/omalauncher/widgets
   curl -fS http://<YOUR-PC-IP>:8765/widget -o 55-anime-filler.owl
   owl-check 55-anime-filler.owl
   ```

The tile sits on your home screen, matches your Omarchy theme, buzzes/notifies when your PC hits filler, and opens a full card with the arc summary when tapped.

Note: on office/campus Wi-Fi that blocks device-to-device traffic, use your Tailscale IP instead of the LAN IP.

### Lock-screen pings with `ntfy` (optional)

Android pauses home-screen widget polling when the screen is off. If you also want pings while your phone is locked:

1. Install the free **ntfy** Android app and subscribe to a random private topic name.
2. Point the daemon at it:
   ```bash
   anime-filler-watch --set-ntfy your-private-topic
   ```

## Uninstall

```bash
./uninstall.sh
```

## Credits

- Bar widget and hover popup built to fit [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (`illogical-impulse` / Quickshell `ii`).
- Phone widget written in OWL for [SimonSchubert/omalauncher](https://github.com/SimonSchubert/omalauncher).
- Filler data from [AnimeFillerList](https://www.animefillerlist.com/), episode summaries and ratings from [TVMaze](https://www.tvmaze.com/) and [Kitsu](https://kitsu.app/).
