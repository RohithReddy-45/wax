"""Makes a small music folder of invented songs: synthesised audio, drawn covers, made-up names."""
import math
import os
import random
import subprocess
import sys
import wave

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

RATE = 22050
HOME = sys.argv[1]
MUSIC = os.path.join(HOME, "Music")

# album: (artist, sky colours top and bottom, sun colour, ridge colour)
ALBUMS = {
    "Evening Static": ("Mira Sol", (44, 22, 66), (236, 112, 82), (255, 206, 120), (38, 16, 48)),
    "Salt & Signal": ("The Harbour Lights", (10, 40, 70), (70, 160, 170), (240, 236, 200), (8, 34, 56)),
    "Northbound": ("Juno Vale", (18, 48, 40), (196, 170, 90), (246, 130, 74), (16, 36, 30)),
    "Small Rooms": ("Arlo Finch", (70, 28, 40), (210, 92, 110), (250, 220, 190), (54, 20, 34)),
}
SONGS = [
    ("Paper Lanterns", "Evening Static", 214, 57),
    ("Night Bus", "Evening Static", 187, 52),
    ("Low Tide", "Salt & Signal", 241, 50),
    ("Saffron", "Salt & Signal", 198, 55),
    ("Copper Sky", "Northbound", 226, 48),
    ("Winter Radio", "Northbound", 179, 53),
    ("Glasshouse", "Small Rooms", 205, 60),
    ("Soft Machinery", "Small Rooms", 232, 45),
    ("Blue Hour", "Evening Static", 195, 49),
]
WORDS = [
    "The kettle hums a minor key",
    "and the window keeps the rain",
    "I left a lantern on the stairs",
    "in case you came again",
    "Paper light on paper walls",
    "the city folds away",
    "we kept the night between our hands",
    "and let it drift till day",
]


def cover(name):
    _, top, bottom, sun, ridge = ALBUMS[name]
    size = 900
    rng = random.Random(name)
    ramp = np.linspace(0, 1, size)[:, None, None]
    sky = np.array(top) * (1 - ramp) + np.array(bottom) * ramp
    image = Image.fromarray(np.repeat(sky, size, axis=1).astype(np.uint8), "RGB")
    glow = Image.new("RGB", image.size, (0, 0, 0))
    cx, cy, r = rng.randint(300, 600), rng.randint(280, 420), rng.randint(150, 200)
    ImageDraw.Draw(glow).ellipse([cx - r, cy - r, cx + r, cy + r], fill=tuple(c // 2 for c in sun))
    glow = glow.filter(ImageFilter.GaussianBlur(70))
    image = Image.fromarray(np.clip(np.array(image, int) + np.array(glow, int), 0, 255).astype(np.uint8))
    draw = ImageDraw.Draw(image)
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=sun)
    for gap in range(8):
        y = cy + r * gap // 9
        draw.rectangle([cx - r, y, cx + r, y + gap + 2], fill=tuple(int(c) for c in sky[min(y, size - 1), 0]))
    for layer in range(3):
        base = 560 + layer * 100
        shade = tuple(int(ridge[i] + (bottom[i] - ridge[i]) * (2 - layer) * 0.22) for i in range(3))
        phase = rng.random() * 6
        points = [(x, base + 55 * math.sin(x / 130 + phase) + 25 * math.sin(x / 47 + phase * 2)) for x in range(0, size + 10, 10)]
        draw.polygon(points + [(size, size), (0, size)], fill=shade)
    path = os.path.join(HOME, f"{name}.jpg")
    image.save(path, quality=92)
    return path


def tune(seconds, root, seed):
    """Soft chords, a bass and a plucked line, with verses louder and quieter so the waveform has a shape."""
    rng = random.Random(seed)
    total = int(seconds * RATE)
    out = np.zeros(total)
    beat = 60 / rng.choice([78, 84, 90, 96])
    chords = [(0, 3, 7), (-4, 0, 3), (3, 7, 10), (-2, 2, 5)]

    def note(midi):
        return 440 * 2 ** ((midi - 69) / 12)

    def add(start, length, freq, level, decay):
        a = int(start * RATE)
        b = min(total, a + int(length * RATE))
        if b <= a:
            return
        t = np.arange(b - a) / RATE
        env = np.minimum(1, t * 25) * np.exp(-t * decay) * np.minimum(1, (length - t) * 8)
        out[a:b] += level * env * (np.sin(2 * np.pi * freq * t) + 0.3 * np.sin(4 * np.pi * freq * t))

    bars = int(seconds / (beat * 4)) + 1
    for bar in range(bars):
        chord = chords[bar % 4]
        at = bar * beat * 4
        swell = 0.35 + 0.65 * abs(math.sin(bar / 7 + seed % 5))
        for step in chord:
            add(at, beat * 4, note(root + step), 0.10 * swell, 0.4)
        for b in range(4):
            add(at + b * beat, beat * 0.9, note(root - 12 + chord[0]), 0.28 * swell, 3.0)
            add(at + b * beat, 0.09, 55, 0.6 * swell, 30)
            for half in range(2):
                if rng.random() < 0.7:
                    pick = note(root + 12 + rng.choice(chord) + rng.choice([0, 0, 12]))
                    add(at + (b + half / 2) * beat, beat * 0.6, pick, 0.16 * swell, 5.0)
    out /= max(1e-9, np.abs(out).max())
    fade = np.minimum(1, np.minimum(np.arange(total), np.arange(total)[::-1]) / (RATE * 3))
    return (out * fade * 28000).astype(np.int16)


os.makedirs(os.path.join(MUSIC, "Playlists"), exist_ok=True)
covers = {name: cover(name) for name in ALBUMS}
for number, (title, album, seconds, root) in enumerate(SONGS):
    raw = os.path.join(HOME, "tone.wav")
    with wave.open(raw, "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(tune(seconds, root, number * 31 + 7).tobytes())
    subprocess.run([
        "ffmpeg", "-nostdin", "-v", "error", "-y", "-i", raw, "-i", covers[album], "-map", "0:a", "-map", "1:v",
        "-c:a", "libmp3lame", "-b:a", "96k", "-c:v", "copy", "-id3v2_version", "3", "-disposition:v", "attached_pic",
        "-metadata", f"title={title}", "-metadata", f"artist={ALBUMS[album][0]}", "-metadata", f"album={album}",
        os.path.join(MUSIC, f"{title}.mp3"),
    ], check=True)
    os.remove(raw)

with open(os.path.join(MUSIC, "Paper Lanterns.lrc"), "w") as lyrics:
    at = 8.0
    for turn in range(3):
        for line in WORDS:
            lyrics.write(f"[{int(at // 60):02d}:{at % 60:05.2f}]{line}\n")
            at += 8.5

for name, picks in {"Late drive": [1, 4, 8, 0], "Rainy morning": [2, 6, 3]}.items():
    with open(os.path.join(MUSIC, "Playlists", f"{name}.m3u"), "w") as playlist:
        playlist.writelines(f"{SONGS[i][0]}.mp3\n" for i in picks)
print("made", len(SONGS), "songs")
