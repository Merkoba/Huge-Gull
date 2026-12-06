# Huge Gull

![](seagulls.jpg)

(image from one of spinningcat's books)

Huge Gull grabs random sections of variable durations from videos and streams and stitches them together into highlight videos.

It supports local video files, direct `.m3u8` / media URLs, YouTube links, and Twitch streams.

## How It Works

1. **Source probing** — Resolves YouTube/Twitch URLs with `yt-dlp` (with automatic cookie fallbacks) and inspects dimensions, duration, and audio tracks with `ffprobe`.
2. **RNG clip sampling** — Randomly picks sources, timestamps, and clip lengths (drawn from a triangular distribution around `--clip-duration ± --clip-diff`) to build a clip pool.
3. **Speech-aware cuts (WebRTC VAD)** — Unless a custom background audio track is set or the source is a live/silent stream, each clip's end is nudged forward using WebRTC's Voice Activity Detection (`webrtcvad`) to find a natural pause in speech instead of cutting abruptly mid-sentence.
4. **Parallel rendering & stitching** — Extracts, scales/pads, fades, and optionally watermarks clips in parallel with `ffmpeg` (CPU, AMD VAAPI, or NVIDIA NVENC with automatic CPU fallback), then concatenates them with stream copy into one or more output videos.

## Requirements

- **Python 3.11+** (with `tkinter` for the GUI)
- **`ffmpeg`** and **`ffprobe`**
- **`yt-dlp`** (for YouTube and Twitch URLs)
- **`mpv`** (optional, default player for `--open`)
- **`notify-send`** / `libnotify` (optional, desktop completion notifications on Linux)

On NixOS, `flake.nix` provides all of these automatically.

## Installation

### NixOS / Nix Flakes

Run directly from the repository:

```bash
./run_nix.sh --gui
./run_nix.sh "https://something.m3u8" --open
```

Or run / install via `nix`:

```bash
# Run directly from GitHub
nix run github:madprops/hugegull -- --gui

# Install into your profile (includes desktop entry & icon)
nix profile install github:madprops/hugegull
```

For development inside the flake shell:

```bash
nix develop
```

### pipx / uv

```bash
pipx install git+https://github.com/madprops/hugegull --force
```

Or with `uv`:

```bash
uv tool install git+https://github.com/madprops/hugegull.git
```

### Manual (virtualenv)

```bash
git clone https://github.com/madprops/hugegull ~/code/hugegull
cd ~/code/hugegull
./install.sh
./run.sh --gui
```

## Usage

Pass one or more local file paths or URLs. If `--name` is omitted, a random two-word filename is generated automatically.

**Basic usage:**

```bash
hugegull "https://something.m3u8"
```

**Local files and multiple sources:**

```bash
hugegull "/path/to/video1.mp4" "/path/to/video2.mkv"
# OR
hugegull --url "https://something.m3u8" --url "https://otherthing.m3u8"
```

**With options:**

```bash
hugegull "https://something.m3u8" --name "nice video" --duration 45 --open
```

**Using environment variables:**

Multiple URLs in `HUGE_URL` are separated by `|`:

```bash
export HUGE_URL="https://something.m3u8|https://otherthing.m3u8"
export HUGE_NAME="nice video"
hugegull
```

## Configuration

Settings are resolved in order of precedence:

1. Command-line arguments
2. TOML configuration file (`~/.config/hugegull/config.toml` by default, created automatically on first run, or custom via `--config`)
3. Environment variables (`HUGE_URL`, `HUGE_NAME`)
4. Built-in defaults

### Configuration File Example

```toml
path = "~/Videos/hugegull"
duration = 35
clip_duration = 6.0
clip_diff = 3.0
fps = 30
crf = 30
gpu = "cpu"
format = "mp4"
resolution = "original"
aspect_ratio = "original"
amount = 1
fade = 0.03
open = false
player = "mpv"
```

### Options Reference

| CLI Flag | TOML Key | Default | Description |
| --- | --- | --- | --- |
| `positional_urls` / `--url` | `urls` | `[]` | Source video URLs or local file paths (Env: `HUGE_URL`, `\|`-separated). |
| `--name` | `name` | random | Output filename without extension (Env: `HUGE_NAME`). |
| `--path` | `path` | `~/Videos/hugegull` | Base directory for `temp/` and `output/` folders. |
| `--amount` | `amount` | `1` | Number of output videos to generate from the clip pool. |
| `--duration` | `duration` | `35` | Target total duration in seconds per output video. |
| `--clip-duration` | `clip_duration` | `6.0` | Average duration in seconds for each sampled clip. |
| `--clip-diff` | `clip_diff` | `3.0` | Variation range (`±`) around `--clip-duration`. |
| `--fps` | `fps` | `30` | Output video frame rate. |
| `--crf` | `crf` | `30` | Video quality/compression factor (`0`–`51`, lower is higher quality). |
| `--fade` | `fade` | `0.03` | Audio fade-in/fade-out duration in seconds per clip (`0` disables). |
| `--gpu` | `gpu` | `cpu` | Hardware encoder: `cpu`, `amd` (VAAPI), or `nvidia` (NVENC). Falls back to CPU on failure. |
| `--format` | `format` | `mp4` | Output container format: `mp4`, `mkv`, `mov`, `ts`. |
| `--resolution` | `resolution` | `original` | Output resolution baseline: `720p`, `1080p`, `1440p`, `4k`, `original`. |
| `--aspect-ratio` | `aspect_ratio` | `original` | Output aspect ratio: `16:9`, `16:10`, `9:16`, `4:3`, `1:1`, `original`. |
| `--watermark` | `watermark` | `""` | Text string overlaid in the bottom-right corner. |
| `--audio` | `audio` | `""` | Path to a custom background audio file (loops to match video length). |
| `--open` | `open` | `false` | Open finished video(s) automatically in `--player`. |
| `--player` | `player` | `mpv` | Video player command used with `--open`. |
| `--multiple` | `multiple` | `false` | Allow multiple instances of Huge Gull to run simultaneously. |
| `--config` | — | `~/.config/hugegull/config.toml` | Path to a custom TOML config file. |
| `--gui` | — | `false` | Launch the graphical user interface. |
| `-v`, `--version` | — | — | Show version and exit. |

## GUI

Launch the Tkinter GUI with `--gui` (or `./run_nix.sh --gui`):

![](gui.png)

### GUI Tips & Shortcuts

- **Click `URL List`** — Paste valid URLs/paths from the clipboard (duplicates are automatically removed).
- **Middle-click `URL List`** — Clear the URL list.
- **Hover any setting label** — Show a tooltip explaining the option.
- **Middle-click any setting label** — Restore that field to its default value.
- **Middle-click `-` / `+`** — Decrement or increment by `0.5` instead of `1`.
- **Save / Load / Default** — Manage named `.toml` presets in `~/.config/hugegull/configs/`.
- **Click `Working`** — Abort an in-progress render and terminate active `ffmpeg` processes.
- **Drag background** — Move the window by dragging empty space or labels.

## Shell Integration

### Fish Shell (`~/.config/fish/config.fish`)

```fish
alias hgg="hugegull"
# Or from a local Nix checkout: alias hgg="~/code/hugegull/run_nix.sh"

function egull
  set -x HUGE_URL (string join "|" $argv)
end
```

Then run:

```fish
egull "https://something.m3u8" "https://otherthing.m3u8"
hgg
```

## License

GNU General Public License v3.0 — see [LICENSE](LICENSE).
