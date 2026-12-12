# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH

export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="robbyrussell-gruvbox"

plugins=(
    git
    archlinux
    zsh-autosuggestions
    zsh-syntax-highlighting
)

source $ZSH/oh-my-zsh.sh

# Check archlinux plugin commands here
# https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins/archlinux

# Display Pokemon-colorscripts
# Project page: https://gitlab.com/phoneybadger/pokemon-colorscripts#on-other-distros-and-macos
#pokemon-colorscripts --no-title -s -r #without fastfetch
#pokemon-colorscripts --no-title -s -r | fastfetch -c $HOME/.config/fastfetch/config-pokemon.jsonc --logo-type file-raw --logo-height 10 --logo-width 5 --logo -

# fastfetch. Will be disabled if above colorscript was chosen to install
# fastfetch with Gruvbox colors (pulls from Kitty)
fastfetch -c $HOME/.config/fastfetch/terminal.jsonc --logo-color-1 yellow --logo-color-2 white

# Set-up icons for files/directories in terminal using lsd
alias ls='lsd'
alias l='ls -l'
alias la='ls -a'
alias lla='ls -la'
alias lt='ls --tree'

# Set-up FZF key bindings (CTRL R for fuzzy history finder) with Gruvbox colors
export FZF_DEFAULT_OPTS="--color=bg+:#3c3836,bg:#282828,spinner:#fb4934,hl:#fabd2f,fg:#ebdbb2,header:#a89984,info:#b8bb26,pointer:#af3a03,marker:#fe8019,fg+:#fbf1c7,prompt:#d79921,hl+:#fabd2f,border:#af3a03"
source <(fzf --zsh)

HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt appendhistory

# ==========================================
# 💫 Productivity & Workflow 
# ==========================================

# Initialize zoxide (Smart cd)
eval "$(zoxide init zsh)"

# Replace standard commands with modern alternatives
alias cat='bat'
alias cd='z'

# Developer Shortcuts
alias c='code .'       # Instantly open current folder in VS Code
alias gs='git status'
alias ga='git add .'
alias gc='git commit -m'
alias gp='git push'

# Quick Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
export PATH="$HOME/.local/bin:$PATH"
