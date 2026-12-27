# Security

Please report vulnerabilities privately through **Security → Report a vulnerability** on the GitHub
repository, not in a public issue. Include your system, the version (`wax --version`) and the steps
to reproduce. You will get a reply within a week.

Worth knowing:

- wax runs `mpv`, `ffmpeg`, `ffprobe`, `yt-dlp` and `curl` from your PATH, and reads the files in your
  music folder with them.
- It reaches the network only to search, download or stream from YouTube, to fetch the cover of a
  song that came from there, to ask lrclib.net for lyrics when you press `f`, and, when you run
  `wax update`, to fetch the latest release and the install script from GitHub.
- It drives `mpv` over a socket in your private runtime folder (a named pipe on Windows). Any program
  running as you can use it.
- It can move music files to the trash, after a confirmation.
- Blood, the language it is built with, is pre-alpha.

Only the latest release is supported.
