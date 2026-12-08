# Editors & AI

## `neovim` (`n`) — Modal terminal editor
LazyVim-based setup in `~/.config/nvim/` with Catppuccin auto dark/light switching.
```sh
n                            # Open Neovim (alias for `nvim`)
n file.php                   # Open file
:Lazy                        # Manage/update plugins
:Mason                       # Manage LSP servers & formatters
```

## `zed` — Fast native GPU-accelerated editor
Configured in `~/.config/zed/settings.json` with Vim mode, JetBrains base keymap, `phpantom` LSP, and system-synced Catppuccin Macchiato/Latte.
```sh
zed .                        # Open current directory in Zed
zed file.go:42               # Open file at line 42
```

## `VSCode` & `cursor`
Settings and keybindings are synced via `./install` to the right OS path (`~/Library/Application Support/...` on macOS, `~/.config/...` on Linux).
```sh
code .                       # Open in VS Code
cursor .                     # Open in Cursor
```

## `claude` — Claude Code CLI
Portable config, hooks, statusline, and skills live in `agents/.claude/` and `agents/.agents/`.
> Keep machine/work-specific overrides (like work `autoMode` rules) in untracked `~/.claude/settings.local.json`.
```sh
claude                       # Start interactive session
claude -p "explain this diff" # One-shot non-interactive prompt
claude --resume              # Resume a previous session
```

## `opencode` — Open-source terminal AI coding agent
Configured in `agents/.config/opencode/opencode.jsonc`. Interactive Zsh wrappers (`opencode` and `opencode2` in `zsh/.config/zsh/functions.zsh`) inject `CONTEXT7_API_KEY` on demand via `with-secrets`, backed by Proton Pass CLI (`pass-cli`), `~/.config/zsh/secrets.env`, and the local OS keyring cache for fast offline launches.
```sh
pass-cli login               # Authenticate Proton Pass CLI (needed for first sync / rotation)
with-secrets --sync          # Refresh cached secrets in OS keyring from Proton Pass
opencode                     # Start OpenCode TUI with injected secrets
opencode2                    # Start OpenCode v2 with injected secrets
command opencode             # Bypass secret injection and run the binary directly
```

## `t3-code` & `copilot-cli`
- **T3 Code**: multi-agent coding desktop/CLI harness (`t3-code@nightly`).
- **GitHub Copilot CLI**: `copilot` in terminal.

## `ollama` — Run LLMs locally
```sh
ollama run llama3.2          # Pull & chat with a local model
ollama list                  # List downloaded models
ollama ps                    # Show currently loaded models
```

## `scriberr` — Local speech-to-text with speaker diarization
Workflow for transcribing recordings:
```sh
ffmpeg -i input.mp4 -c:a libmp3lame -q:a 2 output.mp3
# Launch scriberr from ~/Stream, then open http://localhost:8080
```
