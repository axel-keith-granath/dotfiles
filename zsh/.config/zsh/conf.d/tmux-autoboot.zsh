# Deterministic tmux auto-boot:
# - No running tmux server -> new session "WELCOME"
# - Running tmux server -> new session with random 3-digit ID (100-999)
# - Bypass with NO_TMUX=1
if [[ -o interactive ]] && [[ -t 0 && -t 1 ]] && [[ -z "$TMUX" ]] && [[ -z "$NO_TMUX" ]] && command -v tmux >/dev/null 2>&1; then
  if ! tmux list-sessions >/dev/null 2>&1; then
    exec tmux new-session -s WELCOME
  else
    while true; do
      _sid=$(shuf -i 100-999 -n 1)
      tmux has-session -t "$_sid" 2>/dev/null || break
    done
    exec tmux new-session -s "$_sid"
  fi
fi
