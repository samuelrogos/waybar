#!/usr/bin/env bash
# ~/.config/waybar/scripts/netspeed.sh
# Prints download/upload speed once a second; anything under 1 kB/s shows as 0.

INTERVAL=1

ICON_DOWN=$(printf '\xef\x80\x99')   # U+F019
ICON_UP=$(printf '\xef\x82\x93')     # U+F093

fmt() {
    awk -v b="$1" 'BEGIN {
        if (b >= 1048576)    printf "%.1f MB/s", b / 1048576;
        else if (b >= 1024)  printf "%d kB/s",   b / 1024;
        else                 printf "0 kB/s";
    }'
}

while :; do
    dev=$(ip route show default 2>/dev/null | awk '{print $5; exit}')
    if [ -z "$dev" ]; then
        echo "$ICON_DOWN  0 kB/s   $ICON_UP  0 kB/s"
        sleep "$INTERVAL"
        continue
    fi

    rx1=$(cat "/sys/class/net/$dev/statistics/rx_bytes" 2>/dev/null || echo 0)
    tx1=$(cat "/sys/class/net/$dev/statistics/tx_bytes" 2>/dev/null || echo 0)
    sleep "$INTERVAL"
    rx2=$(cat "/sys/class/net/$dev/statistics/rx_bytes" 2>/dev/null || echo "$rx1")
    tx2=$(cat "/sys/class/net/$dev/statistics/tx_bytes" 2>/dev/null || echo "$tx1")

    down=$(( (rx2 - rx1) / INTERVAL ))
    up=$(( (tx2 - tx1) / INTERVAL ))

    echo "$ICON_DOWN  $(fmt "$down")   $ICON_UP  $(fmt "$up")"
done