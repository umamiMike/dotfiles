# keep PATH free of duplicates (this file runs for every zsh, including nested ones)
typeset -U path PATH

export PATH="$HOME/bin:$PATH"

# moved from .zshrc so non-interactive shells get them too
export PATH=$PATH:~/repos/byoi/bin
export PATH=$PATH:~/go/bin
export PATH=$PATH:~/.config/wilding/shell
export PATH="$HOME/.local/bin:$PATH"
export PATH=$PATH:/Users/mikew/bin/nvim-macos-arm64/bin

# Preferred editor for local and remote sessions
if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR='vim'
else
  export EDITOR='nvim'
fi
# alias python="python3"
