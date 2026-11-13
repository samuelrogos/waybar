#!/usr/bin/env bash
# ~/.config/waybar/scripts/brightness.sh
# Usage: brightness.sh get | up | down

BUSES=(2 3)          # first bus is the one the bar reads from; set both from `ddcutil detect`
STEP=5
CACHE=/tmp/brightness.cache
LOCK=/tmp/brightness.lock

ddc() {
    local bus=$1; shift
    ddcutil --bus "$bus" --noverify --skip-ddc-checks --sleep-multiplier .1 "$@"
}

read_from_monitor() {
    ddc "${BUSES[0]}" --brief getvcp 10 2>/tmp/brightness.err \
        | awk '{ printf "%d", $4 * 100 / $5 }'
}

current() {
    if [ -s "$CACHE" ]; then
        cat "$CACHE"
    else
        v=$(read_from_monitor)
        [ -n "$v" ] || v=50
        echo "$v" > "$CACHE"
        echo "$v"
    fi
}

apply() {
    (
        flock -n 9 || exit 0
        while :; do
            target=$(<"$CACHE")
            sleep 0.3
            [ "$target" != "$(<"$CACHE")" ] && continue
                        for bus in "${BUSES[@]}"; do
                ddc "$bus" setvcp 10 "$target" >/dev/null 2>&1 &
            done
            wait
            [ "$target" = "$(<"$CACHE")" ] && break
        done
    ) 9>"$LOCK" >/dev/null 2>&1 &
}

case "$1" in
    up|down)
        v=$(current)
        if [ "$1" = up ]; then v=$((v + STEP)); else v=$((v - STEP)); fi
        [ "$v" -gt 100 ] && v=100
        [ "$v" -lt 0 ]   && v=0
        echo "$v" > "$CACHE"
        pkill -RTMIN+8 waybar
        apply
        ;;
    get|*)
        current
        ;;
esac