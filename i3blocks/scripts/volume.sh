#!/bin/bash

case $BLOCK_BUTTON in
    1) pavucontrol & ;;  # Left click opens pavucontrol
    3) pactl set-sink-mute @DEFAULT_SINK@ toggle && pkill -RTMIN+10 i3blocks ;;  # Right click toggles mute
esac

# Display current volume/mute status
if pactl get-sink-mute @DEFAULT_SINK@ | grep -q 'yes'; then
    echo "Muted"
else
    pactl get-sink-volume @DEFAULT_SINK@ | awk '/Volume:/ {print $5}'
fi

