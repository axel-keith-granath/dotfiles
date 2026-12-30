# Main interactive Zsh sequence: load conf.d fragments in lexical order.
for _conf in "$ZDOTDIR"/conf.d/*.zsh(N); do
  source "$_conf"
done
unset _conf
