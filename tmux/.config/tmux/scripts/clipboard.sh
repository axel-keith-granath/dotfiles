#!/bin/sh
# Clipboard helper: pipes stdin to xclip if DISPLAY is set
if [ -n "$DISPLAY" ] && command -v xclip >/dev/null 2>&1; then
    xclip -selection clipboard -i
fi
