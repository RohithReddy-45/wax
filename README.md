# wax

A music player for the terminal that looks like a desktop one. A record spins with the cover as its
label and the spectrum ringing it, lists show covers, the seek bar is the song's own waveform, and
the backdrop takes its colours from what is playing.

> [!WARNING]
> **wax is early alpha, and so is the language it is built with.** Expect bugs, rough edges and
> breaking changes.
>
> - [Blood](https://github.com/anomalyco/blood) describes itself as early pre-alpha, with no backward
>   compatibility before 1.0 and known gaps in its ownership checker. A newer Blood release may not
>   build wax.
> - wax can move your music files to the trash. Read the confirmation before pressing `y`.
> - It comes with no warranty (see the [license](LICENSE)).

[![wax playing a song: library, queue, full screen and themes](docs/media/wax.webp)](docs/media/wax.mp4)

The songs and covers in these pictures are invented, made by [scripts/demo](scripts/demo).

## Features

- **A real picture screen** in [kitty](https://sw.kovidgoyal.net/kitty/): a turning record, rounded
  cards, cover thumbnails, large titles and a waveform you can click to seek. Ghostty shows the same
  screen, without the large titles.
- **A text screen everywhere else** (other terminals, tmux, ssh), with a block-character record.
- **YouTube:** search or paste a link, then download a song or a whole playlist, or stream it.
- **Music keeps playing** after you close the screen, with commands for key bindings and scripts.
- **Library** by song, artist, album or newest, with a filter that ignores accents.
- **Playlists** as ordinary `.m3u` files, shared with MPD clients.
- **Synced lyrics** from a file beside the song, or fetched when you ask.
- **30 themes** with a live preview, including one that follows the cover.
- **Few keys**, mostly vim's, and the mouse works too. No Nerd Font needed.
- **Light:** about 1% of a CPU core and 4 MB while playing in kitty, plus mpv's 2% and 65 MB.

![Full screen, with the lyrics following the song](docs/media/fullscreen.png)

## Install

wax plays through [mpv](https://mpv.io), reads and draws with [ffmpeg](https://ffmpeg.org) and
downloads with [yt-dlp](https://github.com/yt-dlp/yt-dlp). Install those first:

| System | Command |
|---|---|
| Arch | `sudo pacman -S mpv ffmpeg yt-dlp curl` |
| Debian, Ubuntu | `sudo apt install mpv ffmpeg yt-dlp curl` |
| Fedora | `sudo dnf install mpv ffmpeg yt-dlp curl` |
| macOS | `brew install mpv ffmpeg yt-dlp` |
| Windows | `winget install shinchiro.mpv Gyan.FFmpeg yt-dlp.yt-dlp`, and make sure `mpv.exe` is on your PATH |

YouTube changes often, so a distribution's `yt-dlp` may be too old to download. If downloads fail,
install a current one.

Then, on Linux (x86-64 or arm64) or a Mac with Apple silicon:

```sh
curl -fsSL https://raw.githubusercontent.com/RohithReddy-45/wax/main/install.sh | sh
```

It downloads the latest release, verifies its checksum and puts `wax` in `~/.local/bin`. Read
[install.sh](install.sh) first if you prefer, or download an archive from the
[releases page](https://github.com/RohithReddy-45/wax/releases) yourself.

On Windows (x86-64), in PowerShell:

```powershell
irm https://raw.githubusercontent.com/RohithReddy-45/wax/main/install.ps1 | iex
```

It verifies the checksum, puts `wax.exe` in `%LOCALAPPDATA%\Programs\wax` and adds that folder to
your PATH. Windows may warn about the program because it is not signed.

**Update** with `wax update`, then `wax stop` once so the player restarts. (0.1.0 and 0.1.1 have no
`update` command: run the install command again.) **Uninstall** with
`curl -fsSL https://raw.githubusercontent.com/RohithReddy-45/wax/main/uninstall.sh | sh`, or on
Windows `irm https://raw.githubusercontent.com/RohithReddy-45/wax/main/uninstall.ps1 | iex`. Your
settings are kept, and music and playlists are never touched.

Optional: `python-mutagen` puts covers inside downloaded files, and `mpv-mpris` gives media keys and
bar widgets on Linux.

### Build from source

You need Blood 0.0.23 and Clang 16 or newer.

```sh
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh
sh install.sh --version 0.0.23
export PATH="$HOME/.blood/bin:$PATH"

git clone https://github.com/RohithReddy-45/wax
cd wax
blood pkg fetch                      # downloads the packages it uses, once
blood build wax.main --release -o wax
```

## Usage

```sh
wax                          # open the player
wax --dir ~/some/folder      # with another music folder
WAX_PLAIN=1 wax              # the text screen, even in kitty
wax --dump --size 120x34     # print one frame as text and exit
```

Your music folder is read from the settings, then MPD's `mpd.conf`, then the desktop's music folder.
With MPD, wax also uses its playlist folder, so both see the same playlists.

## Keys

Press `?` in the app for this list.

| Move | | Play | | Lists | |
|---|---|---|---|---|---|
| `j` `k` | down, up | `space` | pause | `a` | add to queue |
| | | | | `e` | add all that is listed |
| `g` `G` | top, bottom | `h` `l` | seek 5 s | `A` | add to a playlist |
| `ctrl-d` `ctrl-u` | half a page | `H` `L` | previous, next | `d` | remove, or trash (asks) |
| `enter` | play or open | `-` `=` | volume | `J` `K` | reorder |
| `esc` | back | `s` `r` | shuffle, repeat | `S` | save queue as playlist |
| `/` | filter | `m` | mute | `D` | clear queue |
| `1`–`4` | screens | `z` | full screen | `[` `]` | songs, artists, albums, recent |
| `.` | find playing | `v` | record, cover, bars | `u` | rescan |
| `t` | themes | `c` | rows with or without covers | | |

`y` searches YouTube or takes a link. `f` fetches lyrics. `q` closes the screen and leaves the music
playing; `Q` stops it.

The mouse works on the tabs, rows (click again to play), the seek bar, the buttons and the volume.

## Getting music

Press `y`, then paste a link or type a song name. You can also paste a link anywhere in the app.

- `enter` downloads, `a` streams without downloading.
- A playlist link downloads into a folder of its own and becomes a playlist. If you keep everything
  in one folder, set `playlist-folders=off`.
- Downloads carry on if you close the screen.
- Give a playlist again to fetch only what is new in it. wax passes over videos it has fetched
  (recorded in `archive.txt`, and by the address saved inside each file). It also passes over a song
  you have from another upload, when the titles agree and the lengths are within seconds; the
  downloads list names each one. A link to a single song is always fetched, and
  `skip-same-songs=off` turns this off.
- If a download fails, yt-dlp's full account of the last one is in `download-error.log` in the cache
  folder.

Download only what you have the right to, and follow the terms of the site you take it from.

## From scripts and key bindings

```sh
wax toggle | next | prev | stop | status
wax volume +5        wax seek -10
wax add FILE|LINK    wax get LINK
wax update
```

```kdl
// niri, inside binds { }
XF86AudioPlay { spawn "wax" "toggle"; }
XF86AudioNext { spawn "wax" "next"; }
XF86AudioPrev { spawn "wax" "prev"; }
```

```conf
# Hyprland
bindl = , XF86AudioPlay, exec, wax toggle
```

## Themes

`cover` follows the artwork. The rest: midnight, Catppuccin (Mocha, Macchiato, Frappé, Latte), Tokyo
Night, Storm and Day, Gruvbox dark and light, Rosé Pine, Moon and Dawn, Nord, Dracula, One Dark,
Solarized dark and light, Everforest, Kanagawa, Monokai Pro, Ayu Mirage and Dark, GitHub Dark and
Light, Synthwave '84, Night Owl, Material Ocean and paper. Press `t` to preview them.

![The theme list over the queue](docs/media/themes.png)

## Settings

One `key=value` to a line, in `~/.config/wax/config` (`%APPDATA%\wax\config` on Windows).

| Key | Meaning |
|---|---|
| `music`, `playlists` | folders |
| `playlist-folders` | `off` saves playlist downloads straight into the music folder, default `on` |
| `skip-same-songs` | `off` fetches playlist songs even when you have them from another upload, default `on` |
| `theme` | `cover`, `midnight`, `catppuccin mocha`, `tokyo night`, `nord` and the rest, by name |
| `art` | `record`, `cover`, `bars` |
| `rows` | `cozy` (with covers) or `compact` |
| `fps` | frames a second while something moves, default 10 |
| `opacity` | how solid the backdrop is, 0 to 100, default 100 |
| `see-through` | `on` keeps the terminal's background |
| `glyphs` | `plain` or `full`, if wax guesses wrong which characters your screen can show |
| `mpv-args`, `ytdlp-args` | extra arguments, e.g. `ytdlp-args=--cookies-from-browser firefox` if YouTube asks you to sign in |

While open, wax sets the window's background to the theme's, so no frame of another colour shows
round the edges.

## Terminals

| Terminal | Screen |
|---|---|
| kitty | Pictures and large titles |
| Ghostty | Pictures |
| WezTerm | Pictures, by the same protocol, not tried |
| iTerm2, Terminal.app, Windows Terminal, tmux, ssh and the rest | Text |
| The old Windows console and the Linux console | Text, with a plainer record and icons to suit their fonts |

![The text screen](docs/media/text-screen.png)

## Platform support

| System | State |
|---|---|
| Linux x86-64 | Developed and used on an Arch-based desktop with kitty |
| Linux arm64 | Cross-compiled; its tests run in CI on GitHub's ARM runners. Not tried on a desktop |
| macOS (Apple silicon) | Preview. Tried on a virtual Mac running macOS 26 in Ghostty, iTerm2 and Terminal.app. Not tried in kitty |
| Windows 10/11 x86-64 | Preview. Tried on Windows Server 2022 in Windows Terminal and the old console, not yet on Windows 10 or 11 |
| Intel Macs | Not supported: Blood's standard library does not build for them |

On macOS and Windows nobody has yet listened to the sound, and downloading from YouTube is
unconfirmed: the test machines were blocked by YouTube, though searching worked. Reports from both
are very welcome.

## What goes over the network

YouTube, when you search, download or stream, and for the cover of a song that was downloaded from
there and has none of its own. lrclib.net gets the title, artist and length only when you press `f`.
GitHub is asked for the latest release only when you run `wax update`.
wax has no telemetry.

## Building for other systems

From a Linux machine, with `zig` and `llvm-dlltool` installed:

```sh
scripts/dist.sh                 # everything, into dist/
scripts/dist.sh linux-x64       # one target
```

## Contributing

Bug reports, platform testing, themes and fixes are all welcome. Start with
[CONTRIBUTING.md](CONTRIBUTING.md); [docs/architecture.md](docs/architecture.md) explains how the
code is laid out.

## License

[MIT](LICENSE)
