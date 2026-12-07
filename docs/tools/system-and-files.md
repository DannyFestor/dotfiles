# System & Files

## `btop` — Interactive resource monitor
Configured in `~/.config/btop/btop.conf` with Catppuccin Macchiato/Latte themes (switched via `theme-toggle`).
```sh
btop                         # Launch monitor (press `f` to filter processes, `q` to quit)
```

## `dust` — Visual disk space analyzer (`du` replacement)
Shows the biggest directories at a glance with bar charts.
```sh
dust                         # Analyze current directory
dust -r -D -d 1              # Reverse sort, directories only, depth 1
dust -n 20 ~/Library/Caches  # Top 20 space hogs in a specific folder
```

## `duf` — Disk usage / free space (`df` replacement)
```sh
duf                          # Clean table of all mounted filesystems
duf --only local             # Show only local drives
```

## `fastfetch` — Fast system info summary
```sh
fastfetch                    # Print OS, kernel, shell, CPU, RAM, and theme info
```

## `rsync` — Fast incremental file copying
```sh
rsync -avh --progress src/ dest/       # Mirror src/ into dest/ (note trailing slash)
rsync -avh --delete --dry-run src/ dest/  # Preview a destructive sync before running
rsync -avz local/ user@host:/remote/   # Sync over SSH with compression
```

## `hyperfine` — Command-line benchmarking
Statistically rigorous timing with warmup runs and markdown table output.
```sh
hyperfine --warmup 3 'fd foo' 'find . -name "*foo*"'
hyperfine --export-markdown bench.md 'cmd1' 'cmd2'
```

## `tokei` — Fast lines-of-code counter
```sh
tokei                        # Count code/comments/blanks per language in current repo
tokei --sort lines           # Sort languages by line count
```

## `watchexec` — Run commands on file changes
```sh
watchexec -e php -- php artisan test          # Re-run tests when any .php file changes
watchexec -e go -r -- go run ./cmd/server     # Restart (-r) a server on .go changes
watchexec -c -e ts -- pnpm test               # Clear screen (-c) before each run
```

## `just` — Modern project command runner (`make` alternative)
Put a `justfile` in any repo to define ergonomic, cross-platform tasks (no tab-vs-space footguns).
```sh
just                         # Run default recipe
just --list                  # List available recipes in current project
just test                    # Run the `test` recipe
```

## `mole` — macOS disk & cache cleaner
```sh
mo                           # Interactive macOS cleanup & optimization
```

## `syncthing` — Peer-to-peer continuous file sync
Syncs folders directly between your Mac and Omarchy PC without cloud storage.
```sh
syncthing                    # Start daemon (Web UI at http://127.0.0.1:8384)
```
