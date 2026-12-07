#!/bin/bash
# i3blocks [volume] block. Requires `signal=10` in i3blocks/config.

case $BLOCK_BUTTON in
    1) "$HOME/.local/bin/audio-out" & ;;                  # Left click picks the output
    2) pavucontrol & ;;                                   # Middle click opens pavucontrol
    3) "$HOME/.config/i3/scripts/volume-osd" mute ;;      # Right click: mute + OSD + refresh
esac

# Current output's label, then volume/mute status
output=$("$HOME/.local/bin/audio-out" --label)
if [[ $(pamixer --get-mute) == "true" ]]; then
    echo "$output Muted"
else
    echo "$output $(pamixer --get-volume)%"
fi
