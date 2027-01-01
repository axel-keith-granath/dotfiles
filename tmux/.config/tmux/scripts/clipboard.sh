#!/bin/sh
# Clipboard helper for tmux (TTY & Xorg safe): copy | paste
mode="${1:-copy}"

has_xclip() {
    [ -n "$DISPLAY" ] && command -v xclip >/dev/null 2>&1
}

case "$mode" in
    copy)
        if has_xclip; then
            xclip -selection clipboard -i
        else
            cat >/dev/null
        fi
        ;;
    paste)
        if has_xclip; then
            xclip -selection clipboard -o 2>/dev/null | tmux load-buffer - && tmux paste-buffer -p
        else
            tmux display-message "Clipboard paste unavailable (no X11/xclip)"
        fi
        ;;
    *)
        printf 'Usage: %s [copy|paste]\n' "$0" >&2
        exit 1
        ;;
esac

exit 0
