# Pure Zsh aliases (loaded after path.zsh, tools.zsh, and functions.zsh)

# Tmux
alias t="tmux attach || tmux new -s Work"

# Neovim
alias n="nvim"

# PHP/Laravel
alias a="php artisan"
alias amf="php artisan migrate:fresh --seed"
alias sail='sh $([ -f sail ] && echo sail || echo vendor/bin/sail)'

# Git / GitHub
alias gco='git checkout'
alias gcb='git checkout -b'
alias gcd='git branch -D'

# eza (better ls)
if (( $+commands[eza] )); then
  alias ls='eza -lh --group-directories-first --icons=auto'
  alias lsa='ls -a'
  alias lt='eza --tree --level=2 --long --icons --git'
  alias lta='lt -a'
fi

# zoxide (better cd)
if (( $+commands[zoxide] )); then
  alias cd="zd"
fi

# Update all tools
alias update-tooling="up-all"
