# This is the most important part!
export PS1="🍔 "

# PATH modifications
export PATH="$HOME/.bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.cargo/bin:$PATH"

# Environment variables
export HOMEBREW_NO_AUTO_UPDATE=1
export EDITOR=nvim

# Minimal aliases
alias vi="nvim"
alias vim="nvim"
alias tailscale="/Applications/Tailscale.app/Contents/MacOS/Tailscale"
alias reload="source ~/.zshrc"
function g { if [ $# -eq 0 ]; then git status; else git "$@"; fi }
alias ..='cd ..'
alias ../..='cd ../..'
alias ../../..='cd ../../..'
alias ../../../..='cd ../../../..'

alias nncc="nono run --profile claude-code -- claude --dangerously-skip-permissions"
alias buttondown="npx @buttondown/cli"

# Tool activation and completions
eval "$(mise activate zsh)"
autoload -Uz compinit && compinit
source <(jj util completion zsh)

# Conditional sourcing
[ -f ~/.secrets ] && source ~/.secrets

# Sweet customizations
eval "$(starship init zsh)"

alias ls="eza"

fpath+=~/.zfunc; autoload -Uz compinit; compinit

zstyle ':completion:*' menu select
