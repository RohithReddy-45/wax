# wax

A music player for the terminal that looks like a desktop one. A record spins
with the cover as its label and the spectrum ringing it, lists show covers, the
seek bar is the song's own waveform, and the backdrop takes its colours from
what is playing. It needs no Nerd Font.

That screen is drawn with real images, using kitty's graphics protocol. It is
tested in kitty; Ghostty and WezTerm speak the same protocol but are untested,
and only kitty draws the large titles. Other terminals, tmux and ssh get a text
screen with a block-character record. `WAX_PLAIN=1 wax` asks for that one.

Written in [Blood](https://github.com/anomalyco/blood). Early software, and Blood
is pre-alpha, so a toolchain update can break the build.

## Needs

- `mpv`, `ffmpeg`, `yt-dlp`, `curl`
- Optional: `python-mutagen` (puts covers inside downloaded files), `mpv-mpris`
  (media keys and bar widgets)

## Build and run

```sh
blood pkg fetch
blood build --release -o wax
ln -s "$PWD/wax" ~/.local/bin/wax
wax                      # or: wax --dir ~/some/folder
```

Your music folder is read from `~/.config/wax/config`, then MPD's
`mpd.conf`, then the desktop's music folder. With MPD, wax also uses its
playlist folder, so rmpc and wax see the same playlists.

## Keys

Press `?` in the app for this list.

| Move | | Play | | Lists | |
|---|---|---|---|---|---|
| `j` `k` | down, up | `space` | pause | `a` | add to queue |
| `g` `G` | top, bottom | `h` `l` | seek 5 s | `A` | add to a playlist |
| `ctrl-d` `ctrl-u` | half a page | `H` `L` | previous, next | `d` | remove, or trash (asks) |
| `enter` | play or open | `-` `=` | volume | `J` `K` | reorder |
| `esc` | back | `s` `r` | shuffle, repeat | `S` | save queue as playlist |
| `/` | filter | `m` | mute | `D` | clear queue |
| `1`–`4` | screens | `z` | full screen | `[` `]` | songs, artists, albums, recent |
| `.` | find playing | `v` | record, cover, bars | `u` | rescan |
| `t` | themes | `c` | rows with or without covers | | |

`y` searches YouTube or takes a link. `f` fetches lyrics. `q` closes the screen
and leaves the music playing; `Q` stops it.

The mouse works too: tabs, rows (click again to play), the seek bar, the buttons
and the volume.

## macOS and Windows

Both builds are made on Linux with `scripts/dist.sh`. They need the same
programs on the search path, and they are young: Linux is where wax gets used.

On macOS, Ghostty gets the picture screen; iTerm2 and Terminal.app get the text
one. On Windows every terminal gets the text screen. Settings are in
`%APPDATA%\wax\config`, logs in `%LOCALAPPDATA%\wax\cache`.

The old Windows console (not Windows Terminal) and the Linux console have fonts
with fewer shapes, so wax draws them a plainer record and icons.

## Getting music

Press `y`, then paste a link or type a song name. You can also paste a link
anywhere in the app.

- `enter` downloads, `a` streams without downloading.
- A playlist link downloads into its own folder and becomes a playlist.
- Downloads carry on if you close the screen. Songs already fetched are skipped
  (recorded in `archive.txt` in the music folder).
- If a download fails, yt-dlp's full account of the last one is in
  `download-error.log` in the cache folder (`~/.cache/wax`).

## From scripts and key bindings

```sh
wax toggle | next | prev | stop | status
wax volume +5        wax seek -10
wax add FILE|LINK    wax get LINK
```

For niri, inside `binds { }`:

```kdl
XF86AudioPlay { spawn "wax" "toggle"; }
XF86AudioNext { spawn "wax" "next"; }
XF86AudioPrev { spawn "wax" "prev"; }
```

## Settings

`~/.config/wax/config`, one `key=value` per line. Press `t` to pick a theme with
a live preview.

| Key | Meaning |
|---|---|
| `music`, `playlists` | folders |
| `theme` | `cover` (follows the artwork), `midnight`, `catppuccin mocha`, `tokyo night`, `gruvbox dark`, `rose pine`, `nord`, `dracula` and 22 more |
| `art` | `record`, `cover`, `bars` |
| `rows` | `cozy` (with covers) or `compact` |
| `fps` | frames a second while something moves, default 10 |
| `opacity` | how solid the backdrop is, 0 to 100, default 100 |
| `see-through` | `on` keeps the terminal's background |
| `glyphs` | `plain` or `full`, if wax guesses wrong which characters your screen can show |
| `mpv-args`, `ytdlp-args` | extra arguments, e.g. `ytdlp-args=--cookies-from-browser firefox` if YouTube asks you to sign in |

While open, wax sets the window's background to the theme's, so no frame of
another colour shows round the edges.

## Cost

Measured on a laptop in a 150x34 kitty window: paused, next to nothing. Playing,
wax used about 2% of a core and 9 MB, and kitty about 3% to draw it. Full screen,
about 3% and 14 MB, and 5%. `fps=5` roughly halves the drawing; `art=cover`
stops the record.

## What goes over the network

YouTube, when you search, download or stream, and for the cover of a song that
was downloaded from there and has none of its own, once it shows in a list or plays. lrclib.net gets the title, artist and length
only when you press `f`.
