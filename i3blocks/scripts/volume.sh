#!/bin/bash
# i3blocks [volume] block. Requires `signal=10` in i3blocks/config.

case $BLOCK_BUTTON in
    1) pavucontrol & ;;                                   # Left click opens pavucontrol
    3) "$HOME/.config/i3/scripts/volume-osd" mute ;;      # Right click: mute + OSD + refresh
esac

# Display current volume/mute status
if [[ $(pamixer --get-mute) == "true" ]]; then
    echo "Muted"
else
    echo "$(pamixer --get-volume)%"
fi
