# Dev Runtimes & Services

## `mise` — Polyglot runtime & tool version manager
Replaces `nvm`, `pyenv`, `rbenv`, `asdf`, etc. Configured in `~/.config/mise/config.toml`.
```sh
mise list                    # Show installed runtimes and active versions
mise use node@22             # Pin Node 22 in current project (.mise.toml)
mise use -g go@latest        # Set global Go version
mise up --yes                # Upgrade all managed tools
```

## PHP, Composer, FlockPHP & PHPMon
Global Composer config lives in `~/.composer/config.json` (with a **3-day cooldown** and `audit.block-insecure: true`).
```sh
composer global update       # Update global PHP tools
composer audit               # Check project dependencies for known CVEs
a migrate:fresh --seed       # Alias `amf` (where `a` = `php artisan`)
```
On Omarchy, see the [Omarchy PHP Dev Stack](./omarchy-php-stack.md) guide for Flock (`flk`) and its alternatives.

## `pnpm`, `npm`, & `bun`
Both `pnpm` (`minimumReleaseAge: 4320`) and `npm` (`min-release-age=3`) enforce a **3-day release-age cooldown** against supply-chain attacks.
```sh
pnpm install                 # Install project dependencies
pnpm -g update --latest      # Update global pnpm packages
bun run dev                  # Fast JS/TS script runner
```

## `go`
`GOPATH` is set to `~/.local/share/go` in `~/.config/zsh/languages.zsh`; Go versions and Go CLIs are managed via `mise`.
```sh
go test ./...                # Run all tests recursively
go test -race -v ./pkg/...   # Run with race detector
```

## `uv` — Ultra-fast Python package & project manager
Replaces `pip`, `venv`, `pipx`, and `poetry`.
```sh
uv venv                      # Create .venv in milliseconds
uv pip install requests      # Fast pip drop-in
uv tool install ruff         # Install a global Python CLI isolated in its own env
uvx httpie                   # Run a Python CLI ephemerally without installing
```

## Containers (`podman`, `orbstack`, `lazydocker`)
```sh
lazydocker                   # Interactive TUI for containers, logs, and compose stacks
podman ps                    # List running containers
podman compose up -d         # Start services in background
```

## Databases & Search (`postgresql`, `typesense`)
```sh
psql -U postgres -d mydb     # Connect to Postgres
brew services list           # Check running background services on macOS
```

## Web Servers & DNS (`caddy`, `nginx`, `dnsmasq`)
- **`caddy`**: zero-config web server with automatic local/production HTTPS (`caddy file-server --listen :8080`).
- **`nginx` / `dnsmasq`**: local reverse proxy and `.test` DNS resolution.

## `terraform` — Infrastructure as Code
```sh
terraform fmt -recursive     # Format .tf files
terraform validate           # Validate configuration syntax
terraform plan               # Preview infrastructure changes
```
