mkdir -p "$XDG_STATE_HOME/zsh" "$XDG_CACHE_HOME/zsh"

export HISTFILE="$XDG_STATE_HOME/zsh/history"
export HISTSIZE=50000
export SAVEHIST=50000
export ZSH_COMPDUMP="$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION"

# Optional per-user locale overrides (machine locale belongs in /etc/locale.conf)
# export LANG="en_US.UTF-8"

export EDITOR="vim"
export VISUAL="$EDITOR"
export PAGER="less"
export LESSHISTFILE="$XDG_STATE_HOME/less/history"

typeset -U path PATH
path=("$HOME/.local/bin" $path)
export PATH
