# XDG fallbacks for unusual startup where ~/.zshenv was not sourced first
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

mkdir -p "$XDG_STATE_HOME/zsh" "$XDG_STATE_HOME/less" \
         "$XDG_DATA_HOME/zsh" "$XDG_CACHE_HOME/zsh/completion"

export HISTFILE="$XDG_STATE_HOME/zsh/history"
export HISTSIZE=50000
export SAVEHIST=50000

# Keep completion dump/cache and dirstack out of ZDOTDIR.
# COMPDUMPFILE is used by /etc/zsh/zshrc; ZSH_COMPDUMP by zsh-autocomplete.
export COMPDUMPFILE="$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION"
export ZSH_COMPDUMP="$COMPDUMPFILE"
export DIRSTACKFILE="$XDG_STATE_HOME/zsh/dirs"
export GRML_COMP_CACHE_DIR="$XDG_CACHE_HOME/zsh/completion"
export GRML_IMPORTANT_COMMANDS="$XDG_STATE_HOME/zsh/important_commands"

# Optional per-user locale overrides (machine locale belongs in /etc/locale.conf)
# export LANG="en_US.UTF-8"

export EDITOR="vim"
export VISUAL="$EDITOR"
export PAGER="less"
export LESSHISTFILE="$XDG_STATE_HOME/less/history"

typeset -U path PATH
path=("$HOME/.local/bin" $path)
export PATH
