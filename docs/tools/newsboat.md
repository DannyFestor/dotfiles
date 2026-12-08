# Newsboat Guide

How to read feeds with Newsboat as configured in `~/.newsboat/config` and `~/.newsboat/urls`.
Press `?` on any screen to see every key for that screen.

## How Newsboat is laid out

There are three screens. `Enter` goes one level deeper, `q` goes one level back:

**Feed list → Article list → Article**

A **query feed** (the `Unread …` entries at the top of the feed list) is a saved search that looks like a feed.
It collects matching articles from every feed, and its article list shows which feed each article came from.

## Daily routine

1. Press `R` to fetch every feed. Newsboat never reloads on its own.
2. Open `Unread (Last 3 Days)` for a quick look, or `Unread: Tech`, `Unread: Hobbies` or `Unread: Releases`.
3. Read with `Enter`, go back with `q`. `n` jumps to the next unread article.
4. Press `A` to mark the whole feed read when you are done with it.

Feeds without unread articles are hidden, and so are the `--- Section ---` dividers. Press `l` to see the full list.
Articles older than 30 days expire, and each feed keeps at most 30.

## Keys

### Moving around

| Key | Action |
|-----|--------|
| `j` / `k` | Down / up |
| `Ctrl+d` / `Ctrl+u` | Page down / up |
| `Enter` | Open the feed or article |
| `q` | Back (quits on the feed list) |
| `Q` | Quit without asking |
| `?` | Every key for this screen |

### Reading

| Key | Action |
|-----|--------|
| `r` / `R` | Reload the selected feed / all feeds |
| `n` / `p` | Next / previous unread article |
| `N` | Toggle an article read or unread |
| `A` | Mark the feed read |
| `C` | Mark all feeds read |
| `/` | Search all feeds, or the current feed when used in an article list |

### Organising the view

| Key | Action |
|-----|--------|
| `l` | Show or hide feeds without unread articles |
| `t` | Pick a tag (`php`, `go`, `hobby`, `releases`, …) to show only its feeds |
| `Ctrl+t` | Clear the tag |
| `f` | In an article list: pick a quick filter (`Last 24h`, `Last 7 days`, `Unread only`) |
| `F` | Type your own filter, e.g. `title =~ "Postgres"` |
| `Ctrl+f` | Clear the filter |

### Opening links

| Key | Action |
|-----|--------|
| `o` | Open the article in the browser |
| `O` | Open it in the browser and mark it read |
| `,b` | Open it in a background browser tab |
| `,y` | Copy its URL to the clipboard |
| `u` | List every link in the article |

## Recipes

- **Only Go feeds:** `t`, pick `go`. `Ctrl+t` brings everything back.
- **Today's hobby articles:** open `Unread: Hobbies`, press `f`, pick `Last 24h`.
- **The whole structure:** `l` shows every feed under its section divider.

## Tags

Each feed in `~/.newsboat/urls` has:

- one topic: `php`, `go`, `ts`, `rust`, `sql`, `cli`, `ai`, `gaming`, `japan`, `photo`, `music` or `cycling`
- `tech` or `hobby`
- `releases`, `de` or `jp` where they apply
- optionally a `~` tag, which replaces an unclear feed title

## Adding a feed

Add a line under the right divider in `~/.newsboat/urls`, then restart Newsboat and press `R`:

```text
https://example.com/feed.xml "go" "tech"
https://example.com/releases.atom "go" "tech" "releases" "~Example releases"
```
