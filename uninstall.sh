#!/bin/sh
# Removes what install.sh put on this machine, on Linux and macOS.
#
#   curl -fsSL https://raw.githubusercontent.com/RohithReddy-45/wax/main/uninstall.sh | sh
#
# Your settings, saved queue and cache are kept. To remove them too:  ... | sh -s -- --purge
# Music and playlists are never touched.
#
# WAX_BIN_DIR=DIR   where the program was installed (default ~/.local/bin)
set -eu

say() { echo "$*"; }
die() { echo "wax uninstall: $*" >&2; exit 1; }

remove() {
  if [ -e "$1" ] || [ -L "$1" ]; then
    rm -f "${1:?}" || die "could not remove $1"
    say "removed $1"
    found=1
  fi
}

# Everything runs from here, so a half-downloaded script does nothing.
main() {
  purge=0
  for arg in "$@"; do
    case "$arg" in
      --purge) purge=1 ;;
      -h | --help)
        say "usage: uninstall.sh [--purge]   (--purge also deletes wax's settings, queue and cache)"
        return 0
        ;;
      *) die "unknown option $arg" ;;
    esac
  done
  [ -n "${HOME:-}" ] || die "HOME is not set"

  found=0
  program=${WAX_BIN_DIR:-$HOME/.local/bin}/wax
  # Another program may share the name, so only remove one that is recognisably this one.
  if [ -f "$program" ] && ! grep -aq 'a music player for the terminal, with YouTube downloads' "$program"; then
    say "left $program alone: it is a different program called wax"
  else
    remove "$program"
  fi

  data=${XDG_DATA_HOME:-$HOME/.local/share}
  remove "$data/applications/wax.desktop"
  remove "$data/icons/hicolor/scalable/apps/wax.svg"

  settings=${XDG_CONFIG_HOME:-$HOME/.config}/wax
  kept=${XDG_DATA_HOME:-$HOME/.local/share}/wax
  cache=${XDG_CACHE_HOME:-$HOME/.cache}/wax
  if [ "$purge" = 1 ]; then
    remove "$settings/config"
    remove "$kept/queue.m3u"
    remove "$kept/state"
    if [ -d "$cache" ]; then
      rm -rf "${cache:?}" && say "removed $cache" && found=1
    fi
    # Only when empty: anything else in there is not ours to delete.
    rmdir "$settings" "$kept" 2>/dev/null || true
  elif [ -d "$settings" ] || [ -d "$kept" ]; then
    say "kept your settings and queue (use --purge to delete them)"
  fi

  if [ "$found" = 1 ]; then
    say "wax is uninstalled"
  else
    say "nothing to remove; if you installed somewhere else, set WAX_BIN_DIR"
  fi
}

main "$@"
