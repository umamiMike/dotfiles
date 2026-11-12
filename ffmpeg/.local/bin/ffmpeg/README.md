# vid- commands

Small ffmpeg wrappers that chain in a pipeline. Each one reads a video path, makes a new file, and prints the new path.

```
vid-1080 clip.mp4 | vid-double-speed | vid-shrink | vid-out final
```

## How a command behaves

- **Input:** a file path as the argument, or one path on stdin.
- **Output:** only the new file's path on stdout. ffmpeg progress and errors go to stderr.
- **Existing output:** overwritten (`-y`).
- **Never reads stdin itself:** ffmpeg runs with `-nostdin`, so the piped path is not swallowed.

## Where output goes

- **Last step (stdout is a terminal):** next to the source, named from the source plus the step's suffix (`clip_1080.mp4`).
- **Middle step (stdout is piped):** a temp file in `/tmp/vid-pipe/` (or `$TMPDIR/vid-pipe/`), named by a 7-character sha. A `.src` sidecar next to it remembers the original name, so the final file still gets the full name (`clip_1080-double-speed_shrink.mp4`).
- **Cleanup:** each step deletes its own temp input after it succeeds.
- **Captured or redirected output:** `x=$(vid-1080 clip.mp4)` or `> file` counts as piped, so the result stays in the temp dir.
- **A failed step** can leave temp files behind in `/tmp/vid-pipe/`.

## Flags

- **`-s` / `--save`:** first argument on any command. Keeps that step's output next to the source even when piped, and later steps don't delete it. Example: `vid-1080 -s clip.mp4 | vid-shrink | vid-out final`.

## Commands

- **`vid-1080`:** scales to 1920 wide (`scale=1920:-2`), audio copied. Suffix `_1080`. A 16:9 source comes out 1920x1080; other ratios won't be exactly 1080 tall.
- **`vid-shrink`:** cuts file size. H.264 at CRF 28, slow preset, 15 fps, AAC 128k. Suffix `_shrink`. Running it again keeps shrinking and losing quality.
- **`vid-slideshow [seconds]`:** keeps one frame every N seconds (default 3), repeated up to 10 fps. H.264 CRF 28, AAC 64k. Suffix `_slideshow`. Duration is unchanged.
- **`vid-slideshow -d [threshold]`:** starts a new slide when the screen changes by more than the threshold (default 0.01, higher means fewer slides). The default is untuned on real recordings.
- **`vid-double-speed`:** 2x speed, video and audio. Suffix `-double-speed`.
- **`vid-slowmo`:** interpolates to 60 fps, then stretches to half speed. Suffix `_stretch`. Also leaves `_intermediate.mp4` next to the source.
- **`vid-set-fps <fps> [file]`:** changes playback frame rate without re-encoding. Drops audio, H.264 only. Suffix `.x<fps>`.
- **`vid-optimize`:** re-encodes to `.mov` at 1000k bitrate. Suffix `_optimized`.
- **`vid-out [name]`:** end of a pipeline. Moves the last temp file to `name` (prompts for one if omitted). Adds the input's extension if the name has none. Overwrites. A file that isn't a temp one is copied, not moved.

## Files

- **`vid-functions.sh`:** shared helper sourced by every command. Not run directly. It reads the `-s` flag, finds the input, and builds output names.
- **Stow:** this directory is linked into `~/.local/bin/ffmpeg`, which is on PATH. This README is visible there too.
