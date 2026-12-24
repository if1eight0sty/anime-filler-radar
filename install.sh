#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BAR_ONLY=false
SKIP_BAR=false

for arg in "$@"; do
  case "$arg" in
    --bar-only) BAR_ONLY=true ;;
    --skip-bar) SKIP_BAR=true ;;
    -h|--help)
      cat <<EOF
Usage: ./install.sh [OPTIONS]

Options:
  --bar-only   Only restore/install the Quickshell ii bar widget (use after dots-hyprland updates)
  --skip-bar   Install only the daemon, arc guide, and systemd service (no Quickshell changes)
  -h, --help   Show this help message
EOF
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

check_deps() {
  local missing=()
  command -v python3 >/dev/null 2>&1 || missing+=("python")
  command -v playerctl >/dev/null 2>&1 || missing+=("playerctl")
  command -v notify-send >/dev/null 2>&1 || missing+=("libnotify")

  if command -v python3 >/dev/null 2>&1; then
    python3 -c "import requests" 2>/dev/null || missing+=("python-requests")
    python3 -c "import bs4" 2>/dev/null || missing+=("python-beautifulsoup4")
  fi

  if [ "${#missing[@]}" -gt 0 ]; then
    echo "Missing dependencies: ${missing[*]}" >&2
    echo "On Arch Linux, install with:" >&2
    echo "  sudo pacman -S ${missing[*]}" >&2
    exit 1
  fi
}

install_core() {
  echo "==> Installing anime-filler-watch daemon & curated arc guide..."
  mkdir -p "$HOME/.local/bin" \
           "$HOME/.local/share/anime-filler-watch" \
           "$HOME/.config/systemd/user"

  install -m 755 "$SCRIPT_DIR/bin/anime-filler-watch" "$HOME/.local/bin/anime-filler-watch"
  install -m 644 "$SCRIPT_DIR/data/filler_arcs.json" "$HOME/.local/share/anime-filler-watch/filler_arcs.json"
  if [ -f "$SCRIPT_DIR/omalauncher/55-anime-filler.owl" ]; then
    install -m 644 "$SCRIPT_DIR/omalauncher/55-anime-filler.owl" "$HOME/.local/share/anime-filler-watch/55-anime-filler.owl"
  fi
  install -m 644 "$SCRIPT_DIR/systemd/anime-filler-watch.service" "$HOME/.config/systemd/user/anime-filler-watch.service"

  echo "==> Enabling & starting systemd user service..."
  systemctl --user daemon-reload
  systemctl --user enable --now anime-filler-watch.service
  systemctl --user restart anime-filler-watch.service
}

install_quickshell_bar() {
  local qs_dir="$HOME/.config/quickshell/ii"
  local bar_file="$qs_dir/modules/ii/bar/BarContent.qml"

  if [ ! -d "$qs_dir" ] || [ ! -f "$bar_file" ]; then
    echo "==> Quickshell ii not detected at $qs_dir — skipping bar widget."
    echo "    (Daemon & desktop notifications still work everywhere; state is in ~/.cache/anime-filler-watch/state.json)"
    return 0
  fi

  echo "==> Installing Quickshell ii bar widget..."
  install -m 644 "$SCRIPT_DIR/quickshell-ii/services/AnimeFiller.qml" \
                 "$qs_dir/services/AnimeFiller.qml"
  install -m 644 "$SCRIPT_DIR/quickshell-ii/modules/ii/bar/AnimeFillerIndicator.qml" \
                 "$qs_dir/modules/ii/bar/AnimeFillerIndicator.qml"
  install -m 644 "$SCRIPT_DIR/quickshell-ii/modules/ii/bar/AnimeFillerPopup.qml" \
                 "$qs_dir/modules/ii/bar/AnimeFillerPopup.qml"

  # Idempotently patch BarContent.qml
  python3 - "$bar_file" <<'PY'
import sys
from pathlib import Path

bar_path = Path(sys.argv[1])
text = bar_path.read_text(encoding="utf-8")

if "AnimeFillerIndicator" in text:
    print("    BarContent.qml already wired — no duplicate added.")
    sys.exit(0)

snippet = """
            // Anime Filler Radar indicator
            AnimeFillerIndicator {
                Layout.leftMargin: 6
                Layout.alignment: Qt.AlignVCenter
            }"""

anchor = """            // Weather
            Loader {
                Layout.leftMargin: 4
                active: Config.options.bar.weather.enable

                sourceComponent: BarGroup {
                    WeatherBar {}
                }
            }"""

if anchor in text:
    new_text = text.replace(anchor, anchor + "\n" + snippet, 1)
    bar_path.write_text(new_text, encoding="utf-8")
    print("    Patched BarContent.qml cleanly.")
else:
    # Fallback: insert right before the closing brace of rightSectionRowLayout
    idx = text.rfind("        }\n    }\n}")
    if idx != -1:
        new_text = text[:idx] + snippet + "\n" + text[idx:]
        bar_path.write_text(new_text, encoding="utf-8")
        print("    Patched BarContent.qml (fallback anchor).")
    else:
        print("    WARNING: Could not auto-patch BarContent.qml — add AnimeFillerIndicator {} manually.", file=sys.stderr)
        sys.exit(0)
PY
}

if [ "$BAR_ONLY" = true ]; then
  install_quickshell_bar
else
  check_deps
  install_core
  if [ "$SKIP_BAR" = false ]; then
    install_quickshell_bar
  fi
fi

echo ""
echo "Done! Anime Filler Radar is live."
echo "Test it anytime with:"
echo "  ~/.local/bin/anime-filler-watch --test \"Naruto: Shippuden - Episode 57\" --notify"
