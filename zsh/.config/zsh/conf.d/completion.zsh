# Completion cache and initialization under XDG paths.
zstyle ':completion:*' cache-path "$XDG_CACHE_HOME/zsh/completion"
if ! (( $+functions[compdef] )); then
  autoload -Uz compinit && compinit -d "$COMPDUMPFILE"
fi
