# Contributing to wax

Thanks for helping. The most useful contributions right now are testing on macOS and Windows, and
reports from terminals we have not tried.

## Set up

You need [Blood](https://github.com/anomalyco/blood) 0.0.23, Clang 16 or newer, and `mpv`, `ffmpeg`,
`yt-dlp` and `curl`.

```sh
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh
sh install.sh --version 0.0.23
export PATH="$HOME/.blood/bin:$PATH"
blood pkg fetch          # once, in the cloned repository
```

Blood is pre-alpha and changes without backward compatibility, so use the version above.
`blood guide` documents the language offline.

## Work on it

```sh
blood check                              # types and ownership
blood test                               # tests
blood lint                               # advice and warnings
blood build wax.main -o wax              # binary
./wax --dump --size 120x34               # one frame as text, no terminal needed
scripts/smoke.sh ./wax                   # drive a real player, silently, in a throwaway home
```

See [docs/architecture.md](docs/architecture.md) for where things live.

To try a build without touching your own settings or running player, point `XDG_CONFIG_HOME`,
`XDG_CACHE_HOME`, `XDG_DATA_HOME` and `XDG_RUNTIME_DIR` at a temporary folder, and put
`mpv-args=--ao=null` in its `wax/config` to keep it silent.

## Ground rules

- **Never block the screen.** Anything slow is a job in its own process (`jobs.blood`).
- **Add a test with each change.** Painting takes state and a grid, so most screens can be checked
  without a terminal.
- **Mind narrow windows.** Unsigned arithmetic traps on underflow. The size-sweep tests paint every
  screen at many sizes; keep new panels inside them.
- **Keep drawing cheap.** A picture is made once and then only moved or cropped.
- **Nothing destructive without a confirmation.** Files go to the trash, never straight to deletion.
- **Say what you tested.** If you could not run something on a platform or terminal, write that in
  the pull request.

## Adding a theme

In `src/theme.blood`, add the name to `theme_names()` and its palette at the same position. Use the
theme's published colours and link the source in your pull request.

## Pull requests

1. Fork and branch from `main`.
2. Make sure `blood check` and `blood test` pass.
3. Describe what changed and why, with a screenshot or `--dump` output for visual changes.

Do not commit binaries or `dist/`. By contributing you agree that your work is released under the
[MIT license](LICENSE), and that you follow the [code of conduct](CODE_OF_CONDUCT.md).

## Releasing

1. Set the same version in `package.blood` and `src/util.blood`, and update `CHANGELOG.md`.
2. Write `docs/release-notes/vX.Y.Z.md`.
3. Run `scripts/package.sh`, which builds `dist/release/` with checksums (needs `zig` and `zip`).
   CI builds the same files on every change and installs the Windows one.
4. Publish:

```sh
gh release create vX.Y.Z dist/release/* --title "wax X.Y.Z (alpha)" --notes-file docs/release-notes/vX.Y.Z.md
```

Do not add `--prerelease` while there is no stable release: `install.sh` downloads the "latest"
release, and GitHub never counts a prerelease as latest.

## Retaking the screenshots

`scripts/demo/run.sh PATH/TO/wax-linux-x64 OUTPUT_DIR` takes them inside a Docker container with
invented songs and covers, so nothing from your machine appears. Copy the results into `docs/media/`.
