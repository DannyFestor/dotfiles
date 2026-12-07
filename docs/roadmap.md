# Dotfiles Roadmap

Follow-up sessions and improvements deferred from the initial cross-platform modernization pass.

## Next Dedicated Sessions

### 1. Zsh Deep-Dive & Refactor
- Re-architect `~/.config/zsh/` into clean, purposeful modules (`path.zsh`, `options.zsh`, `aliases.zsh`, `tools.zsh`, `languages.zsh`, plus OS-specific `macos.zsh` / `linux.zsh`).
- Audit startup latency (`zprof`), lazy-load heavy completions (`gcloud`, `bun`), and refine history/completion ergonomics alongside `atuin`.
- Clean up `up-all` to gracefully skip tools that aren't installed on the current OS (macOS vs Omarchy).

### 2. Neovim Lua Audit & Tweaks
- Review `~/.config/nvim/` for idiomatic Lua and LazyVim best practices.
- Fix annoyances from the old `todo`:
  - PHP Treesitter indentation / auto-tabbing behavior.
  - `gS` splitjoin keybinding.
  - Dashboard shortcut customization.
- Prune unused plugins and check `lazy-lock.json` hygiene.

### 3. Newsboat Feed Curation & Grouping
- Organize `~/.newsboat/urls` using **tags** (e.g. `"php"`, `"go"`, `"linux"`, `"ai"`), **visual dividers** (`"--- PHP ---"`), and **query feeds** (virtual folders per topic/language).
- Curate a fresh list of engineering blogs, release feeds, and newsletters.

### 4. Omarchy PHP Dev Stack + Waybar
- Build a pleasant Laravel/Symfony local dev workflow on Omarchy (DNS `.test`, auto-SSL, mail catching, DBs):
  - Evaluate **Yerd** (Linux release — DNS, SSL, mail, debugging, managed DBs), **FrankenPHP + Caddy**, and **DDEV**.
- Add custom **Waybar** modules/widgets (e.g. PHP version / running dev services status).

### 5. Omarchy 4.6 Fresh-Install Test (Christmas)
- Run `./install --packages` on a fresh Omarchy 4.6 install.
- Verify `omarchy/.config/hypr/bindings.lua` and `foot.ini` live (especially any new 4.6 dock/binding changes).
- Verify `theme-toggle` integration with Omarchy's native theme switcher.

## Future Quality-of-Life Ideas

- **Proton Pass CLI (`pass-cli`)**: replace plaintext `~/.config/zsh/secrets.zsh` with on-demand secret injection from Proton Pass.
- **`macos/defaults.sh`**: scripted macOS preferences (fast key repeat, Finder extensions & hidden files, Dock auto-hide/speed, screenshot folder).
- **Portable `~/.ssh/config` skeleton**: commit a clean base config with `Include config.d/*` so work/private hosts stay untracked.
- **Finish macOS "Omarchy-fication"**: polish FlashSpace workspaces, SketchyBar plugins/colors, and Karabiner rules.
- **Work-specific Claude Code `autoMode`**: keep machine/org-specific rules in untracked `~/.claude/settings.local.json` while keeping portable defaults in `agents/.claude/settings.json`.
