#!/usr/bin/env bash
#
# pcdoc installer — symlinks `pcdoc` onto your PATH.
# Usage:  ./install.sh            # install for current user (~/.local/bin)
#         sudo ./install.sh -g    # install system-wide (/usr/local/bin)
#         ./install.sh -u         # uninstall
#
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)/pcdoc"

dest_dir="$HOME/.local/bin"; scope="user"
mode="install"
for a in "$@"; do
  case "$a" in
    -g|--global) dest_dir="/usr/local/bin"; scope="system" ;;
    -u|--uninstall) mode="uninstall" ;;
    -h|--help) sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
  esac
done

link="$dest_dir/pcdoc"

if [[ "$mode" == "uninstall" ]]; then
  rm -f "$link" && echo "✓ removed $link" || echo "nothing to remove at $link"
  exit 0
fi

[[ -f "$SRC" ]] || { echo "✗ pcdoc not found next to installer"; exit 1; }
chmod +x "$SRC"
mkdir -p "$dest_dir"
ln -sf "$SRC" "$link"
echo "✓ installed: $link -> $SRC ($scope)"

case ":$PATH:" in
  *":$dest_dir:"*) echo "✓ $dest_dir is on your PATH — just run: pcdoc" ;;
  *) echo "⚠ $dest_dir is not on PATH. Add to your shell rc:"
     echo "    export PATH=\"$dest_dir:\$PATH\"" ;;
esac
