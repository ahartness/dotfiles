# ~/.config/fish/config.fish

# Editor
set -gx EDITOR nvim
set -gx VISUAL zed

# Paths
fish_add_path $HOME/.local/bin
fish_add_path $HOME/.cargo/bin

# Aliases
alias ll 'ls -lah'
alias la 'ls -A'
alias .. 'cd ..'
alias ... 'cd ../..'
alias zed 'zeditor'

# Git Aliases
alias gs 'git status'

# Neovim Aliases
alias nv 'nvim .'
alias vim 'nvim'

# Tmux aliases
alias t 'tmux attach || tmux new-session'
alias ta 'tmux attach -t'
alias tn 'tmux new-session'
alias tl 'tmux list-sessions'
alias tk 'tmux kill-session -t'

# Disable the default greeting message
set -g fish_greeting

# Interactive-only configurations
if status is-interactive
    # Initialize optional prompt tools here
end
