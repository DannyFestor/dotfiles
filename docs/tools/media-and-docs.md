# Media & Docs

## `ffmpeg` — Audio & video Swiss army knife
```sh
# Compress an MP4 (CRF 18 = near-lossless, 23 = default, 28 = smaller)
ffmpeg -i input.mp4 -vcodec libx264 -crf 20 -acodec aac output.mp4

# Trim a clip without re-encoding (instant)
ffmpeg -ss 00:01:15 -to 00:02:00 -i input.mp4 -c copy clip.mp4

# Extract MP3 audio (e.g. for Scriberr transcription)
ffmpeg -i input.mp4 -vn -c:a libmp3lame -q:a 2 output.mp3

# Convert screen recording to a crisp GIF (2-pass palette)
ffmpeg -i screen.mov -vf "fps=15,scale=960:-1:flags=lanczos,split[s0][s1];[s0]palettegen[p];[s1][p]paletteuse" out.gif

# Strip audio track from a video
ffmpeg -i input.mp4 -c copy -an muted.mp4
```

## `yt-dlp` — Video & audio downloader
```sh
yt-dlp "https://..."                         # Best quality video + audio
yt-dlp -x --audio-format mp3 "https://..."   # Audio only as MP3
yt-dlp -f "bestvideo[height<=1080]+bestaudio" "https://..."
yt-dlp --write-auto-subs --sub-lang en "https://..."
```

## `imagemagick` (`magick`) — Image conversion & batch processing
```sh
magick input.png -quality 85 output.webp     # Convert PNG to WebP
magick input.jpg -resize 1200x output.jpg    # Resize to 1200px wide (keep aspect ratio)
magick mogrify -format webp *.png            # Batch-convert all PNGs in folder
```

## `exiftool` — Inspect & strip image/file metadata
```sh
exiftool photo.jpg                           # Print all EXIF/GPS metadata
exiftool -all= photo.jpg                     # Strip all metadata (creates _original backup)
exiftool -all= -overwrite_original photo.jpg # Strip metadata in-place
```

## `poppler` — PDF command-line utilities
```sh
pdftotext document.pdf - | less              # Extract text from PDF to stdout
pdfinfo document.pdf                         # Page count, author, size
pdftoppm -png -r 150 doc.pdf page            # Render each PDF page to PNG
```

## `glow` — Terminal Markdown reader
Renders Markdown with syntax highlighting, tables, and an interactive TUI browser.
```sh
glow README.md                               # Render a Markdown file
glow -p docs/tools/data-network-and-api.md   # Open in pager mode
glow docs/tools/                             # Interactive TUI browser for a folder
```

## `newsboat` — Terminal RSS/Atom feed reader
Configured in `~/.newsboat/config` with Vim keybindings (`j`/`k`/`Ctrl+d`/`Ctrl+u`) and cross-platform browser opening.
Newsboat never reloads on its own: press `R` to fetch every feed.
```sh
newsboat                     # Open reader
```

Workflow: start from the query feeds at the top (`Unread (Last 3 Days)`, `Unread: Tech`, `Unread: Hobbies`, `Unread: Releases`).
Feeds without unread articles are hidden; `l` shows the full list, grouped under `--- Section ---` dividers.

Tags in `~/.newsboat/urls`: each feed has one topic (`php`, `go`, `ts`, `rust`, `sql`, `cli`, `ai`, `gaming`, `japan`, `photo`, `music`, `cycling`), plus `tech` or `hobby`, plus `releases`, `de` or `jp` where they apply.

| Key | Action |
|-----|--------|
| `R` / `r` | Reload all feeds / the selected feed |
| `l` | Show or hide feeds without unread articles |
| `t` / `Ctrl+t` | Show only feeds with a tag / clear the tag |
| `f` / `Ctrl+f` | In an article list: apply a quick filter (`Last 24h`, `Last 7 days`, `Unread only`) / clear it |
| `A` | Mark the feed read |
| `o` | Open the article in the browser |
| `,b` | Open the article in a background browser tab |
| `,y` | Copy the article URL to the clipboard |

Articles older than 30 days expire, and each feed keeps at most 30.
