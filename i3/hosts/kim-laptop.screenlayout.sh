#!/bin/sh
# kim-laptop monitor layout. Save a profile per setup once, e.g.
#   autorandr --save mobile    (panel only)
#   autorandr --save docked    (with the external monitor)
# and this picks whichever matches what is connected.
autorandr --change

# i3bar's tray lives on the primary output; fall back to the built-in panel.
if ! xrandr --query | grep -q ' connected primary '; then
    panel=$(xrandr --query | awk '/^eDP[^ ]* connected/ {print $1; exit}')
    [ -n "$panel" ] && xrandr --output "$panel" --primary
fi
