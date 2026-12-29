# Changelog

## 0.1.3 (2026-12-29)

- wax opens at once: a saved queue is on screen before mpv has started.
- Resizing the window redraws it several times faster. The turning label is drawn one angle at a
  time, and the record and cards take less work.
- The large headings no longer vanish a moment after wax opens.

## 0.1.2 (2026-12-28)

- `wax update` installs the latest release over the copy you ran, after checking the download.
- A playlist song you already have from another upload is not fetched again, when the titles agree
  and the lengths are within seconds. The downloads list names each one. `skip-same-songs=off` turns
  this off.
- `playlist-folders=off` saves playlist downloads straight into the music folder.
- A different song whose file name is taken is saved with the video's ID in its name.
- A few unavailable videos no longer show a whole playlist download as failed.

## 0.1.1 (2026-12-27)

- Lighter: in kitty, wax uses about half the CPU, and the ring around the record is no longer
  reloaded every frame. mpv starts without the scripts for its window, saving CPU and about 11 MB.
  The text screen sends the terminal a third less. Recordings over 20 minutes are not unpacked for a
  waveform.
- `e` queues everything in the list, or everything a filter left. `x` no longer removes songs.
- A playlist that names missing files skips them and says how many.
- Songs already in your library are not downloaded again, even if the record of downloads is lost.
- A compact window has a plain background instead of a picture that sat in a frame.
- Fixed a flicker where words appeared before their pictures had moved.

## 0.1.0 (2026-12-27)

The first release.

- A picture screen in kitty and Ghostty, and a text screen everywhere else.
- Library by song, artist, album or newest; queue; `.m3u` playlists.
- YouTube search, download of songs and playlists, and streaming.
- Synced lyrics, 30 themes, mouse support, and commands for key bindings.
- Linux (x86-64, arm64), with preview builds for macOS on Apple silicon and Windows.
