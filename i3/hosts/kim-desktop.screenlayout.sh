#!/bin/sh
# kim-desktop monitor layout: DP-0 primary at 3440x1440@144, everything else off.
# Second monitor (DP-1, portrait, right of DP-0), for when it's plugged back in:
# xrandr --output DP-0 --primary --mode 3440x1440 --rate 144 --pos 0x0 --rotate normal --output DP-1 --mode 1920x1080 --rate 144 --pos 3440x0 --rotate left --output DP-2 --off --output DP-3 --off --output DP-4 --off --output DP-5 --off --output HDMI-0 --off --output HDMI-1 --off
xrandr --output DP-0 --primary --mode 3440x1440 --rate 144 --pos 0x0 --rotate normal --output DP-1 --off --output DP-2 --off --output DP-3 --off --output DP-4 --off --output DP-5 --off --output HDMI-0 --off --output HDMI-1 --off
