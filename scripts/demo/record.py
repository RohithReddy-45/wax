"""Runs wax in kitty on a virtual screen, drives it with real keys, and captures it.

Run inside the demo container with /demo holding this folder and the `wax` binary.
Writes the screenshots, wax.mp4 and wax.webp to /out.
"""
import os
import signal
import subprocess
import time

W, H = 1280, 760
HOME = os.environ["HOME"]
os.environ.update(DISPLAY=":99", LIBGL_ALWAYS_SOFTWARE="1", COLORTERM="truecolor", XDG_RUNTIME_DIR="/tmp/run")
SOCKET = "unix:/tmp/kitty.sock"
WAX = "/demo/wax"


def run(*args):
    return subprocess.run(args, capture_output=True, text=True).stdout


def key(*names, pause=0.7):
    for name in names:
        run("xdotool", "key", "--clearmodifiers", name)
        time.sleep(pause)


def wait_for(word, seconds=60):
    for _ in range(seconds * 2):
        if word in run("kitty", "@", "--to", SOCKET, "get-text"):
            return
        time.sleep(0.5)
    raise SystemExit(f"never saw {word!r}")


def shot(name, settle=2.0):
    time.sleep(settle)
    subprocess.run(["ffmpeg", "-nostdin", "-v", "error", "-y", "-f", "x11grab", "-draw_mouse", "0",
                    "-video_size", f"{W}x{H}", "-i", ":99", "-frames:v", "1", f"/out/{name}.png"], check=True)


def open_wax(extra=()):
    env = dict(os.environ, **dict(extra))
    # On the command line: from the config file, kitty adds its process number to the name.
    term = subprocess.Popen(["kitty", "-c", "/tmp/kitty.conf", "--listen-on", SOCKET, WAX, "--dir", f"{HOME}/Music"], env=env)
    wait_for("wax")
    time.sleep(3)
    window = run("xdotool", "search", "--class", "kitty").split()
    if window:
        run("xdotool", "windowfocus", window[-1])
    return term


os.makedirs("/tmp/run", mode=0o700, exist_ok=True)
os.makedirs(f"{HOME}/.config/wax", exist_ok=True)
with open(f"{HOME}/.config/wax/config", "w") as prefs:
    prefs.write("mpv-args=--ao=null\ntheme=cover\nfps=20\n")
with open("/tmp/kitty.conf", "w") as conf:
    conf.write(f"""linux_display_server x11
font_family JetBrains Mono
font_size 12
initial_window_width {W}
initial_window_height {H}
remember_window_size no
window_padding_width 0
allow_remote_control yes
enable_audio_bell no
cursor_blink_interval 0
update_check_interval 0
""")

screen = subprocess.Popen(["Xvfb", ":99", "-screen", "0", f"{W}x{H}x24", "-nolisten", "tcp"])
time.sleep(2)
term = open_wax()

# A queue worth showing: the song with lyrics plays first. The library is sorted by title, so
# it is five rows down.
key("2")
time.sleep(3)
for _ in range(5):
    key("j", pause=0.2)
key("Return")
time.sleep(1.5)
# Adding a song moves the cursor on to the next one.
for letter in ["j", "a", "a", "a", "k", "k", "k", "k", "k", "k", "a", "a", "k", "k", "k", "k", "a"]:
    key(letter, pause=0.2)
for _ in range(10):
    key("k", pause=0.05)
for _ in range(5):
    key("j", pause=0.1)
run(WAX, "seek", "62")
time.sleep(4)
shot("library")

video = subprocess.Popen(["ffmpeg", "-nostdin", "-v", "error", "-y", "-f", "x11grab", "-draw_mouse", "0",
                          "-framerate", "20", "-video_size", f"{W}x{H}", "-i", ":99",
                          "-c:v", "libx264", "-preset", "veryfast", "-crf", "20", "-pix_fmt", "yuv420p", "/tmp/raw.mp4"])
time.sleep(3)
key("j", "j", "j", pause=0.5)
key("1", pause=2.5)
key("z", pause=4.5)
key("z", pause=1.0)
key("t", pause=1.0)
key("j", "j", "j", "j", pause=0.8)
key("Escape", pause=0.8)
key("2", pause=2.0)
video.send_signal(signal.SIGINT)
video.wait()

key("z", pause=1)
shot("fullscreen", 4)
key("z")
key("1")
shot("queue")
key("t", "j", "j", "j", pause=0.6)
shot("themes")
key("Escape")
key("q", pause=2)
term.wait(timeout=20)

# What a terminal without pictures gets.
term = open_wax({"WAX_PLAIN": "1"})
key("2")
shot("text-screen", 4)
key("Q", pause=2)
term.wait(timeout=20)
screen.terminate()

subprocess.run(["ffmpeg", "-nostdin", "-v", "error", "-y", "-i", "/tmp/raw.mp4", "-c:v", "libx264", "-preset", "slow",
                "-crf", "28", "-pix_fmt", "yuv420p", "-movflags", "+faststart", "/out/wax.mp4"], check=True)
subprocess.run(["ffmpeg", "-nostdin", "-v", "error", "-y", "-i", "/tmp/raw.mp4", "-vf", "fps=12,scale=960:-1:flags=lanczos",
                "-c:v", "libwebp_anim", "-loop", "0", "-quality", "68", "-compression_level", "5", "/out/wax.webp"], check=True)
