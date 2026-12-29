# How wax is put together

One Blood package, `src/`. Two things run besides the screen:

- **mpv**, started detached. It holds the queue and keeps playing when the screen closes. wax talks to
  it over its JSON IPC: a Unix socket, or a named pipe on Windows.
- **Jobs**, `wax __job KIND ...`, one process for each slow thing: decoding a song, cutting a cover,
  reading tags, searching, downloading. Each writes a log that ends `WAXEXIT n`, which is how the
  screen knows it is done.

The screen itself is one loop on one thread: take in mpv's reports and finished jobs, paint, wait for
a key or the next frame.

| File | What is in it |
|---|---|
| `main.blood` | Arguments, the terminal and the loop |
| `app.blood` | What is on screen and what the keys act on |
| `input.blood` | Keys, the mouse and pasted text |
| `tick.blood` | What happens without a key: reports, finished jobs, motion |
| `view.blood`, `deck.blood`, `lists.blood` | The text screen: frame, now-playing side, list side |
| `gview.blood` | The picture screen |
| `gfx.blood`, `canvas.blood`, `pictures.blood` | kitty graphics: retained pictures and what is drawn on them |
| `draw.blood`, `record.blood` | Cell painting and the block-character record |
| `glyphs.blood` | Stand-ins for the old Windows console and the Linux console |
| `theme.blood` | The themes |
| `mpv.blood`, `winpipe.blood` | The player and the Windows pipe |
| `jobs.blood` | The jobs |
| `library.blood`, `playlists.blood`, `lyrics.blood` | The music folder, `.m3u` files and lyrics |
| `art.blood`, `thumbs.blood`, `audio.blood` | Covers, list thumbnails, waveform and spectrum |
| `youtube.blood` | Searching and downloading with yt-dlp |
| `same.blood` | What in a playlist you already have, and what to fetch |
| `update.blood` | `wax update` |
| `remote.blood` | `wax toggle` and friends, and the saved queue |
| `platform.blood` | What differs between Linux, macOS and Windows |
| `config.blood`, `util.blood` | Settings, folders and small helpers |
| `wax_tests.blood` | Tests |

## The picture screen

Text is drawn in cells as usual. Pictures are uploaded to the terminal once and sit under the text;
after that a frame only says where each goes or which part of it shows. The turning record label is a
picture for each of 48 angles, each drawn the first time it comes round and then only swapped in, so a
resize does not wait for all of them. Every bar of the ring at every height is on one sheet, and a
frame only picks which to show.

Anything that moves must not be uploaded again: the terminal pays for every byte of it.

wax holds each frame back itself (synchronised output), words and pictures together.

## Where it can go wrong

- Blood is pre-alpha. Pin the version.
- On Windows, a program that inherits output from a process without a console gets a console window of
  its own. Jobs send their tools' output to a file.
- mpv's report of a change can arrive after the next key press. Changes are numbered, and reports are
  ignored until the answer to the latest one has come.
