# Everything needed to take the screenshots, away from any real home directory.
FROM debian:trixie-slim
RUN apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends \
    ca-certificates ffmpeg fontconfig fonts-jetbrains-mono fonts-noto-core kitty libgl1-mesa-dri libglx-mesa0 \
    mpv procps python3 python3-numpy python3-pil xdotool xvfb yt-dlp curl >/dev/null && fc-cache -f
