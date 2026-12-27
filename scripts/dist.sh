#!/bin/sh
# Builds wax for every supported system from a Linux machine, into dist/.
#   scripts/dist.sh [linux-x64 linux-arm64 macos-arm64 windows-x64]
# Needs blood, clang, zig and llvm-dlltool.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
dist=$root/dist
work=${XDG_CACHE_HOME:-$HOME/.cache}/wax-build
mkdir -p "$dist" "$work"
cd "$root"
blood pkg fetch
[ $# -gt 0 ] || set -- linux-x64 linux-arm64 macos-arm64 windows-x64

for target in "$@"; do
  echo "== $target"
  case "$target" in
    linux-x64|linux-arm64)
      # Static against musl, so the download does not depend on the distribution's libraries.
      arch=x86_64; cpu=x86-64
      [ "$target" = linux-arm64 ] && arch=aarch64 && cpu=generic
      [ -f "$work/musl-$arch/usr/lib/libc.a" ] || sh scripts/musl-sysroot.sh "$arch" "$work/musl-$arch"
      # A foreign architecture links through zig, which brings the matching runtime.
      cc=${BLOOD_CC:-clang}
      [ "$target" = linux-arm64 ] && cc="$root/scripts/cross/link-linux-arm64.sh"
      BLOOD_CC="$cc" BLOOD_CPU=$cpu BLOOD_MUSL_SYSROOT="$work/musl-$arch" \
        blood build wax.main --release --target "$arch-unknown-linux-musl" -o "$dist/wax-$target" ;;
    macos-arm64)
      BLOOD_CC="$root/scripts/cross/link-macos.sh" \
        blood build wax.main --release --target "$target" -o "$dist/wax-$target" ;;
    windows-x64)
      llvm-dlltool -m i386:x86-64 -d scripts/cross/sync.def -l "$work/libwaxsync.a"
      BLOOD_CPU=x86-64 WAX_WINDOWS_LIBS="$work" BLOOD_CC="$root/scripts/cross/link-windows.sh" \
        blood build wax.main --release --target windows-x64 -o "$dist/wax-$target.exe" ;;
    *) echo "unknown target $target" >&2; exit 2 ;;
  esac
done
ls -l "$dist"
