# Git & GitHub

## `git` — Version control
Configured in `~/.gitconfig` with `delta` as pager, `zdiff3` merge conflicts, and SSH URL rewriting for GitHub.
```sh
git status -sb               # Short status with branch info
git log --oneline --graph -n 20
git switch -c feat/my-thing  # Create & switch to a new branch
git restore -p file.php      # Interactively discard hunks
git worktree add ../wt-fix fix/bug  # Parallel checkout in another folder
```

## `delta` — Syntax-highlighted Git pager (default)
Automatically used by `git diff`, `git show`, and `git log -p`. Supports `n`/`N` to jump between files.
```sh
git diff                     # Uses delta automatically
git -c delta.side-by-side=true diff   # One-off side-by-side view
delta fileA.txt fileB.txt    # Diff two arbitrary files outside git
```

## `diff-so-fancy` — Classic Git diff formatter (fallback)
Kept installed as a 1-line fallback in `~/.gitconfig` if you ever want to compare against `delta`.
```sh
git -c core.pager="diff-so-fancy | less --tabs=4 -RF" diff
```

## `lazygit` — Terminal UI for Git
Full interactive Git workflow (staging hunks/lines, interactive rebase, stash, worktrees).
```sh
lazygit                      # Launch in current repo
# Key bindings:
#   Space    stage/unstage file or hunk   c   commit
#   P / p    push / pull                  b   branches
#   s        stash                        ?   help
```

## `gh` — GitHub CLI
```sh
gh pr list                   # List open PRs in current repo
gh pr checkout 123           # Check out PR #123 locally (alias: `gh co 123`)
gh pr create --fill          # Create PR from commit messages
gh pr checks --watch         # Watch CI checks live
gh pr view --web             # Open current branch's PR in browser
gh repo clone owner/repo     # Clone a repository
```

## `gh-dash` — Terminal dashboard for GitHub PRs & Issues
Configured in `~/.config/gh-dash/config.yml`.
```sh
gh dash                      # Open dashboard (requires `gh extension install dlvhdr/gh-dash`)
```

## `git-filter-repo` — Safe history rewriting
Modern replacement for `git filter-branch` (removing accidentally committed secrets or large files).
```sh
git filter-repo --path secrets.txt --invert-paths   # Purge a file from all commits
```

## `prune-merged-worktrees` — Clean up finished worktrees
Custom script in `~/.local/bin/prune-merged-worktrees`. Removes linked worktrees whose PR is merged/closed (only if clean and pushed).
```sh
prune-merged-worktrees              # Prune worktrees for current repo
prune-merged-worktrees ~/work/app   # Prune worktrees for a specific repo
```
