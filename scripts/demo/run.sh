#!/bin/sh
# usage (on a Linux machine with Docker): run.sh PATH/TO/wax-linux-x64 OUTPUT_DIR
# Takes the screenshots and the short recording inside a throwaway container with invented songs
# and covers. Nothing from the host is visible to it, and it has no network.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
binary=$1; out=$2
mkdir -p "$out"
docker build -q -t wax-demo "$here" >/dev/null
docker rm -f wax-demo-run >/dev/null 2>&1 || true
docker create --name wax-demo-run --hostname studio --network none --memory 3g --cpus 3 wax-demo sh -c '
  set -e
  mkdir -p /home/dev /out
  HOME=/home/dev python3 -I /demo/library.py /home/dev
  HOME=/home/dev python3 -I /demo/record.py
' >/dev/null
docker cp "$here/." wax-demo-run:/demo
docker cp "$binary" wax-demo-run:/demo/wax
docker start -a wax-demo-run
docker cp wax-demo-run:/out/. "$out"
docker rm wax-demo-run >/dev/null
ls -l "$out"
