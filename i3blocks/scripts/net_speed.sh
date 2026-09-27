#!/bin/bash
# i3blocks [network] block: receive/transmit rate of the interface that holds
# the default route, so the same block works on wired and Wi-Fi machines.
# An interface can still be forced: net_speed.sh <iface>

IFACE="${1:-$(ip route show default 2>/dev/null | awk '{print $5; exit}')}"
if [[ -z $IFACE ]]; then
    echo "offline"
    exit 0
fi
RX_PREV_FILE="/tmp/i3blocks_rx_$IFACE"
TX_PREV_FILE="/tmp/i3blocks_tx_$IFACE"

get_bytes() {
    cat "/sys/class/net/$IFACE/statistics/$1" 2>/dev/null || echo 0
}

RX_NOW=$(get_bytes rx_bytes)
TX_NOW=$(get_bytes tx_bytes)

RX_PREV=$(cat "$RX_PREV_FILE" 2>/dev/null || echo 0)
TX_PREV=$(cat "$TX_PREV_FILE" 2>/dev/null || echo 0)

echo "$RX_NOW" > "$RX_PREV_FILE"
echo "$TX_NOW" > "$TX_PREV_FILE"

RX_RATE=$((RX_NOW - RX_PREV))
TX_RATE=$((TX_NOW - TX_PREV))

# Convert to kB/s
RX_KB=$(awk "BEGIN {printf \"%.1f\", $RX_RATE/1024}")
TX_KB=$(awk "BEGIN {printf \"%.1f\", $TX_RATE/1024}")

if [[ "$RX_PREV" == "0" ]]; then
    echo "Calculating..."
else
    echo " $RX_KB kB/s  $TX_KB kB/s"
fi
