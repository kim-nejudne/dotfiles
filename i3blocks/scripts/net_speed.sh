#!/bin/bash
# i3blocks [network] block: receive/transmit rate of the interface that holds
# the default route, so the same block works on wired and Wi-Fi machines.
# An interface can still be forced: net_speed.sh <iface>

IFACE="${1:-$(ip route show default 2>/dev/null | awk '{print $5; exit}')}"
if [[ -z $IFACE ]]; then
    echo "offline"
    exit 0
fi
# Per user: two logins sharing a file in /tmp can't update each other's.
STATE="${XDG_RUNTIME_DIR:-/run/user/$UID}/net_speed_$IFACE"

get_bytes() {
    cat "/sys/class/net/$IFACE/statistics/$1" 2>/dev/null || echo 0
}

RX_NOW=$(get_bytes rx_bytes)
TX_NOW=$(get_bytes tx_bytes)

NOW=$EPOCHREALTIME

read -r PREV RX_PREV TX_PREV 2>/dev/null < "$STATE"
echo "$NOW $RX_NOW $TX_NOW" > "$STATE"

# kB/s over the time since the last run
rate() {
    awk -v bytes="$1" -v now="$NOW" -v prev="$PREV" 'BEGIN {printf "%.1f", bytes / 1024 / (now - prev)}'
}

# No earlier reading, or the counters restarted with the interface
if [[ -z $TX_PREV ]] || (( RX_NOW < RX_PREV || TX_NOW < TX_PREV )); then
    echo "Calculating..."
else
    echo " $(rate $((RX_NOW - RX_PREV))) kB/s  $(rate $((TX_NOW - TX_PREV))) kB/s"
fi
