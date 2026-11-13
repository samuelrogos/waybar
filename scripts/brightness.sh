BUS=2
STEP=5
CACHE=/tmp/brightness.cache
LOCK=/tmp/brightness.lock
DDC=(ddcutil --bus "$BUS" --noverify --skip-ddc-checks --sleep-multiplier .1)
read_from_monitor() {
    "${DDC[@]}" --brief getvcp 10 2>/tmp/brightness.err \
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
            sleep 0.3                                  # wait for scrolling to settle
            [ "$target" != "$(<"$CACHE")" ] && continue
            nice -n 19 "${DDC[@]}" setvcp 10 "$target" >/dev/null 2>&1
            [ "$target" = "$(<"$CACHE")" ] && break    # changed mid-write? go again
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
        pkill -RTMIN+8 waybar      # instant bar update, reads the cache
        apply
        ;;
    get|*)
        current
        ;;
esac