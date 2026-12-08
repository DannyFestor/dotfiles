# Omarchy PHP Dev Stack

How to run PHP, Laravel and Symfony projects locally on Omarchy.
[Flock](https://flockphp.com) is the stack these dotfiles pick: native PHP processes, `.test` domains, HTTPS, mail, Xdebug and databases, no containers.
Five alternatives follow at the end. The dotfiles install none of them.

Every stack here wants ports 80 and 443 and the `.test` domain, so run one at a time.

## Flock

### Before you install

Flock needs `systemd-resolved` as the system resolver. Arch does not enable it by default:

```sh
sudo systemctl enable --now systemd-resolved
sudo ln -sf ../run/systemd/resolve/stub-resolv.conf /etc/resolv.conf
```

Ports 80 and 443 must be free. This prints only a header line when nothing listens on them:

```sh
sudo ss -ltnp '( sport = :80 or sport = :443 )'
```

Stop whatever the output names, for example `sudo systemctl disable --now nginx`.

### Install

The Arch package is `flockphp-bin`, built from the `.deb` of each Flock release:

```sh
omarchy pkg add flockphp-bin
```

As of December 2026 the package is not in the AUR yet: AUR registrations are closed, so Flock cannot publish it ([flock-php/flock#128](https://github.com/flock-php/flock/issues/128)). For now, `flockphp-bin` is commented out in `omarchy/packages.txt` so `./install --packages` does not fail; uncomment it once published.
Until then, build the same package from Flock's repository:

```sh
git clone https://github.com/flock-php/flock.git ~/.cache/flock-src
cd ~/.cache/flock-src/linux/packaging/aur/flockphp
makepkg -si
```

`makepkg` builds the release that `_tag` in the `PKGBUILD` names (currently `1.0.0` on `main`). Bump `_tag` to the latest release tag (for example `1.3.0`) before running `makepkg -si` so you get the current release and the tray icon fix from 1.2.0+.

### First run

Open **Flock** from the app launcher and click **Set Up Flock**, or run `flk install` in a terminal. It asks for your password once. Setup:

- adds Flock's `bin` folder to your `PATH` in `~/.zshrc`, which here is the dotfiles' stowed `zsh/.zshrc`: check `git status` in the dotfiles repo afterwards
- registers a `flock@<user>` systemd service that starts at boot
- points `systemd-resolved` at Flock's DNS for `*.test`
- creates a local certificate authority and trusts it in the system store, Firefox and Chromium

Open a new terminal, then check that everything runs and `.test` resolves:

```sh
flk status
```

### `flk` and `flock`

The package installs the command as `flk`, because `/usr/bin/flock` is util-linux's file-locking tool.
After setup, Flock's own `flock` comes first on your `PATH` and hands every command it does not know to the system `flock`, so scripts that lock files keep working.
These dotfiles add no `flock` alias on Linux. This guide uses `flk`.

### Daily commands

| Command | What it does |
|---------|--------------|
| `flk park ~/Code` | Serve every folder in `~/Code` as `<folder>.test` |
| `flk link` | Serve the current folder as `<folder>.test` |
| `flk link --secure` | Same, over HTTPS |
| `flk secure acme` / `flk unsecure acme` | Switch `acme.test` to HTTPS / back to HTTP |
| `flk status` | Daemon, web server, DNS and services, and whether `.test` resolves |
| `flk start` / `flk stop` / `flk restart` | Control the daemon and its services |
| `flk php list` | Installed PHP versions |
| `flk php install 8.5` | Install PHP 8.5 |
| `flk use 8.5` | Make PHP 8.5 the default |
| `flk pin php 8.4` | Pin the current project to PHP 8.4 (writes `.flockrc`) |

### `.test` domains and HTTPS

Flock adds `/etc/systemd/resolved.conf.d/flock.conf`, which sends only `.test` lookups to its DNS server on port 53535.
It checks every minute that resolution still works. A VPN that takes over `.test` breaks it, and `flk status` reports that.

`flk secure` issues certificates from Flock's own authority, which setup already trusts. The authority only signs for `.test` and `localhost`.

### Mail

Flock catches mail over SMTP on port 2525. Read it with `flk mail` or in the Flock window. Point a Laravel app at it in `.env`:

```dotenv
MAIL_MAILER=smtp
MAIL_HOST=127.0.0.1
MAIL_PORT=2525
MAIL_USERNAME="${APP_NAME}"
MAIL_PASSWORD=null
MAIL_SCHEME=null
```

The username gives each app its own inbox.

### Debugging

Every PHP version ships with Xdebug. Your IDE listens on port 9003.

```sh
flk xdebug on                # Enable Xdebug (flk xdebug off to disable, flk xdebug to show the state)
flk debug artisan migrate    # Run one CLI command under Xdebug
```

A browser request starts a session when it carries the `XDEBUG_SESSION` cookie or `XDEBUG_TRIGGER=1`.

### Databases and services

Flock runs PostgreSQL, MySQL, MariaDB, MongoDB, Valkey, Meilisearch, Typesense and RustFS as native processes that start with the daemon.

```sh
flk services install postgres    # PostgreSQL on 5432, user postgres, no password
flk services install mysql 8.4   # MySQL on 3306, user root, no password
flk services create-db mysql acme
```

### MCP server

Register Flock's MCP server with an AI client:

```sh
flk mcp install --client claude-code   # Also: cursor, vscode, windsurf, codex
flk mcp status
```

### Tray icon

Flock shows a status icon with sites, mail, dumps and logs. Omarchy's bar shows it in its built-in tray, so no Waybar or bar widget is needed.
Flock releases before 1.2.0 drew the icon as a solid square in Omarchy's bar ([flock-php/flock#130](https://github.com/flock-php/flock/issues/130)).

## Alternatives

None of these are in `omarchy/packages.txt`. Stop Flock (`flk stop`) before you try one.

### Yerd

A rootless Rust daemon with a desktop app, a CLI and prebuilt PHP. Download `Yerd_Linux_x86_64_v<version>.pkg.tar.zst` from [the releases page](https://github.com/forjedio/yerd/releases), then:

```sh
omarchy update
sudo pacman -U ./Yerd_Linux_x86_64_v<version>.pkg.tar.zst
sudo yerd elevate                    # Once: trust the CA, route *.test, bind 80/443
yerd park ~/Code                     # ~/Code/blog -> http://blog.test
yerd link my-app ~/Code/my-app       # -> http://my-app.test
yerd secure my-app                   # -> https://my-app.test
yerd install php 8.5 && yerd use 8.5 # Install PHP 8.5 and make it the default
yerd doctor                          # Diagnose problems (yerd doctor fix to repair)
```

The desktop app's first-run screen runs the `elevate` step for you.

### Lerd

Herd-style tooling on rootless Podman: Nginx, PHP-FPM and services run as containers. Needs Podman 4.5 or newer, a systemd user session, and ports 80, 443 and 5300.

```sh
curl -fsSL https://lerd.sh/install.sh | bash   # Installs lerd and runs lerd install
loginctl enable-linger "$USER"                 # Keep the user session's containers running
cd ~/Code/my-app && lerd link                  # -> https://my-app.test
lerd open                                      # Open the site in the browser
lerd isolate 8.4                               # Use PHP 8.4 for this project
lerd service start postgres
lerd status
```

The AUR also has a community `lerd-bin` package.

### Native Arch stack

Everything from the Arch repositories, run as systemd services. You wire it together yourself.

```sh
omarchy pkg add php php-fpm caddy dnsmasq mkcert xdebug mariadb postgresql mailpit
```

**PHP-FPM.** Arch's pool listens on `/run/php-fpm/php-fpm.sock`. Run it as your own user so apps can write `storage/`, and let Caddy use the socket. In `/etc/php/php-fpm.d/www.conf`:

```ini
user = <you>
group = <you>
listen.owner = caddy
listen.group = caddy
```

**Xdebug.** Uncomment both lines in `/etc/php/conf.d/xdebug.ini`:

```ini
zend_extension=xdebug.so
xdebug.mode=debug
```

**`*.test` DNS.** Have dnsmasq answer `*.test` on a spare port, and send only `.test` lookups there. Add to `/etc/dnsmasq.conf`:

```ini
listen-address=127.0.0.1
port=53535
bind-interfaces
no-resolv
address=/test/127.0.0.1
```

and create `/etc/systemd/resolved.conf.d/test.conf`:

```ini
[Resolve]
DNS=127.0.0.1:53535
Domains=~test
```

**Caddy.** Arch's `caddy.service` hides `/home` (`ProtectHome=true`). Run `sudo systemctl edit caddy` and add:

```ini
[Service]
ProtectHome=read-only
```

If `ls -ld ~` shows your home is not traversable by others, give Caddy access with `setfacl -m u:caddy:x ~ ~/Code`. Then add a site to `/etc/caddy/Caddyfile`:

```caddyfile
my-app.test {
	tls internal
	root * /home/<you>/Code/my-app/public
	php_fastcgi unix//run/php-fpm/php-fpm.sock
	file_server
}
```

**HTTPS.** `tls internal` signs with Caddy's local authority. For mkcert certificates instead, run `mkcert -install` and `mkcert my-app.test`, and point `tls` at the two files it writes.

**Start it all:**

```sh
sudo systemctl enable --now php-fpm caddy dnsmasq mailpit
sudo systemctl restart systemd-resolved
sudo mariadb-install-db --user=mysql --basedir=/usr --datadir=/var/lib/mysql
sudo systemctl enable --now mariadb   # Or postgresql, after initdb
```

Mailpit's web UI is on http://localhost:8025 and its SMTP port is 1025.

### FrankenPHP + Caddy

A single binary: Caddy with PHP built in. The AUR has `frankenphp-bin`, or use the upstream script:

```sh
curl https://frankenphp.dev/install.sh | sh   # Then move the frankenphp binary into ~/.local/bin
```

Add `127.0.0.1 my-app.test` to `/etc/hosts`, then put a `Caddyfile` in the project root. Port 8443 avoids needing root for 443:

```caddyfile
{
	frankenphp
}

my-app.test:8443 {
	tls internal
	root public/
	encode zstd br gzip
	php_server {
		try_files {path} index.php
	}
}
```

```sh
frankenphp run              # From the project root: https://my-app.test:8443
frankenphp php-server       # Or: serve the current folder with no Caddyfile
```

Or run the container, which serves the current folder on 80 and 443:

```sh
docker run -v .:/app/public -p 80:80 -p 443:443 -p 443:443/udp dunglas/frankenphp
```

### DDEV

Per-project Docker containers with PHP, a web server, a database and Mailpit. `ddev-bin` pulls in `docker`, `docker-buildx` and `mkcert`.

```sh
omarchy pkg add ddev-bin
sudo systemctl enable --now docker
sudo usermod -aG docker "$USER"   # Log out and back in afterwards
mkcert -install                   # Once: trust DDEV's HTTPS certificates
```

A new Laravel project:

```sh
mkdir my-app && cd my-app
ddev config --project-type=laravel --docroot=public
ddev start
ddev composer create-project laravel/laravel
ddev launch
```

Sites are served at `https://<project>.ddev.site` by default. Use `ddev config --project-tld=test` for `.test` instead.

```sh
ddev mailpit          # Open Mailpit in the browser
ddev xdebug           # Enable Xdebug (ddev xdebug off to disable)
ddev describe         # URLs, ports and services of the project
```
