# Data, Network & API

## `jq` — Command-line JSON processor (practical guide)
`jq` is a filter language for JSON: you pass data in, and chain transformations with `|`.

### Mental Model
- `.` = the whole JSON input (pretty-printed)
- `.foo.bar` = access nested object keys
- `.[]` = unpack every element of an array (turns `[a, b, c]` into a stream `a`, `b`, `c`)
- `[ ... ]` = wrap a stream back into a JSON array
- `select(condition)` = keep only items matching the condition
- `-r` (`--raw-output`) = strip quotes from output strings (essential when piping to other shell commands!)

### Everyday Recipes
```sh
# 1. Pretty-print & syntax-highlight JSON
curl -s https://api.github.com/repos/cli/cli | jq .

# 2. Grab a single field (raw, no quotes)
jq -r '.name' composer.json

# 3. List all keys of an object
jq 'keys' package.json

# 4. Extract one field from every item in an array
curl -s https://api.github.com/users/danny/repos | jq -r '.[].name'

# 5. Filter an array by a condition
jq '.[] | select(.status == "open") | .title' issues.json

# 6. Build a smaller/reshaped JSON object per item (wrapped back in an array)
jq '[.[] | {id, title, author: .user.login}]' issues.json

# 7. Count items in an array
jq 'length' items.json
jq '[.[] | select(.active)] | length' users.json

# 8. Sort & group
jq 'sort_by(.created_at) | reverse' events.json
jq 'group_by(.type) | map({type: .[0].type, count: length})' events.json

# 9. Update a field in-place (pipe to a temp file)
jq '.version = "2.0.0"' package.json > tmp.json && mv tmp.json package.json

# 10. Combine with shell variables safely using --arg
jq --arg env "prod" '.[] | select(.env == $env)' deploys.json
```

## `fx` — Interactive JSON explorer (when you don't want to write `jq`)
Great companion to `jq` when you just want to visually browse a huge API response.
```sh
curl -s https://api.github.com/repos/cli/cli | fx
cat response.json | fx
# Inside fx: arrow keys/hjkl to expand/collapse, `/` to search, `y` to copy path/value, `q` to quit
```

## `yq` — `jq` for YAML, TOML, and XML
Uses the same mental model as `jq`, but for YAML/TOML configs (GitHub Actions, Kubernetes, Docker Compose).
```sh
yq '.services | keys' docker-compose.yml
yq '.jobs.build.steps[].name' .github/workflows/ci.yml
yq -o=json '.' config.yaml                  # Convert YAML to JSON
```

## `xh` — Modern, friendly HTTP client (`curl`/`httpie` replacement)
Fast Rust CLI with automatic JSON formatting, syntax highlighting, and clean syntax.
```sh
xh https://api.github.com/repos/cli/cli     # Simple GET (pretty-printed)
xh POST https://httpbin.org/post name=Danny role=dev   # JSON POST (`=` sends string)
xh POST https://httpbin.org/post count:=5 active:=true # `:=` sends raw JSON number/bool
xh GET https://api.example.com/me Authorization:"Bearer $TOKEN"
xh -h https://example.com                   # Print response headers only
```

## `curl` — Universal HTTP client + handy one-liners
```sh
curl -sS https://wttr.in/Tokyo              # Weather in terminal
curl -sS https://ipinfo.io                  # Your public IP & geolocation
curl -I https://example.com                 # Fetch headers only
curl -fsSL https://example.com/file.tar.gz -o file.tar.gz  # Fail on error, follow redirects
```

## `wget` & `aria2` — File downloaders
```sh
wget -c https://example.com/large.iso       # Resume (-c) an interrupted download
aria2c -x 8 -s 8 https://example.com/big.zip # Multi-connection accelerated download
```

## `posting` & `harlequin` — Terminal API & SQL IDEs
- **`posting`**: terminal Postman/Insomnia for saved API collections (`posting`).
- **`harlequin`**: terminal SQL IDE for Postgres, SQLite, DuckDB (`harlequin mydb.sqlite`).

## `tailscale` — Mesh VPN
```sh
tailscale status             # See all connected devices (Mac, Omarchy PC, servers)
tailscale ping omarchy       # Check direct vs relay latency
```

## `ssh` — Portable OpenSSH config (`~/.ssh/config`)
Managed by the `ssh` Stow package (`ssh/.ssh/config`) with cross-platform `Host *` defaults (`AddKeysToAgent`, `UseKeychain` via `IgnoreUnknown`, and keepalives) and `Include config.d/*` placed **above** `Host *` so per-host entries win under OpenSSH's first-match-wins rules.

- **Private & work hosts:** Keep machine-specific or sensitive host blocks untracked in `~/.ssh/config.d/` (for example `~/.ssh/config.d/work` with `0600` permissions). `./install` pre-creates `~/.ssh/config.d` and enforces `0700` on `~/.ssh` and `~/.ssh/config.d` plus `0600` on `~/.ssh/config`.
- **Migrating an existing config:** If `./install` backed up a previous `~/.ssh/config` to `~/.ssh/config.pre-dotfiles.bak`, move your host blocks into `~/.ssh/config.d/` (for example `~/.ssh/config.d/local`), verify with `ssh -G <host>`, and remove the `.bak` file once satisfied.
```sh
# Inspect the effective SSH settings for any host
ssh -G example.com | grep -E '^(hostname|user|addkeystoagent|serveralive)'

# Move backed-up host definitions into config.d/ (after removing duplicate Host * defaults)
cp ~/.ssh/config.pre-dotfiles.bak ~/.ssh/config.d/local && chmod 600 ~/.ssh/config.d/local
```
