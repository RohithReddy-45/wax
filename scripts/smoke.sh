#!/bin/sh
# usage: scripts/smoke.sh PATH/TO/wax
# Drives a real player from the command line, silently: add a song, pause it, stop it. Runs in a
# throwaway home, so it cannot reach your settings or a player of yours. Needs mpv and ffmpeg.
set -eu
[ $# -eq 1 ] || { echo "usage: $0 PATH/TO/wax" >&2; exit 2; }
wax=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")

home=$(mktemp -d)
export HOME="$home"
unset XDG_CONFIG_HOME XDG_CACHE_HOME XDG_DATA_HOME XDG_RUNTIME_DIR
trap '"$wax" stop >/dev/null 2>&1 || true; rm -rf "${home:?}"' EXIT

mkdir -p "$home/.config/wax" "$home/Music"
# No sound, and no need for a sound card.
echo "mpv-args=--ao=null" >"$home/.config/wax/config"
ffmpeg -nostdin -v error -f lavfi -i "sine=frequency=440:duration=60" -metadata title="Test Tone" "$home/Music/tone.mp3"

expect() {
  said=$("$wax" status)
  echo "status: $said"
  case "$said" in "$1"*) ;; *) echo "smoke: expected '$1'" >&2; exit 1 ;; esac
}

"$wax" add "$home/Music/tone.mp3"
sleep 2
expect "playing"
# Without a private runtime folder, the player's socket lives in our own cache.
[ -S "$home/.cache/wax/run/mpv.sock" ] || { echo "smoke: no socket in the cache folder" >&2; exit 1; }
"$wax" toggle
sleep 1
expect "paused"
"$wax" stop
sleep 2
expect "wax is not playing"
[ ! -e "$home/.cache/wax/run/mpv.sock" ] || { echo "smoke: the socket was left behind" >&2; exit 1; }
echo "smoke: ok"
