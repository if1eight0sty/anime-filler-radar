#!/usr/bin/env bash
set -euo pipefail

echo "==> Stopping and disabling anime-filler-watch.service..."
systemctl --user disable --now anime-filler-watch.service 2>/dev/null || true

echo "==> Removing installed files..."
rm -f "$HOME/.local/bin/anime-filler-watch"
rm -f "$HOME/.config/systemd/user/anime-filler-watch.service"
rm -rf "$HOME/.local/share/anime-filler-watch"
rm -rf "$HOME/.cache/anime-filler-watch"
systemctl --user daemon-reload 2>/dev/null || true

qs_dir="$HOME/.config/quickshell/ii"
bar_file="$qs_dir/modules/ii/bar/BarContent.qml"
if [ -d "$qs_dir" ]; then
  echo "==> Removing Quickshell ii widget files..."
  rm -f "$qs_dir/services/AnimeFiller.qml"
  rm -f "$qs_dir/modules/ii/bar/AnimeFillerIndicator.qml"
  rm -f "$qs_dir/modules/ii/bar/AnimeFillerPopup.qml"

  if [ -f "$bar_file" ] && grep -q "AnimeFillerIndicator" "$bar_file"; then
    python3 - "$bar_file" <<'PY'
import re, sys
from pathlib import Path

p = Path(sys.argv[1])
text = p.read_text(encoding="utf-8")
text = re.sub(
    r"\n\s*// Anime Filler Radar indicator\n\s*AnimeFillerIndicator\s*\{[^}]*\}\n?",
    "\n",
    text,
)
p.write_text(text, encoding="utf-8")
print("    Cleaned BarContent.qml.")
PY
  fi
fi

echo "Uninstalled Anime Filler Radar cleanly."
