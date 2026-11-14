#!/usr/bin/env bash
# Now-playing text for waybar. Spotify first, any other player as fallback.
PLAYERS="spotify,%any"
SEP=$'\x1f'
ICON=$(printf '\xef\x80\x81')   # U+F001
last=""

emit() {
    local line status title artist out
    line=$(playerctl -p "$PLAYERS" metadata --format "{{status}}${SEP}{{xesam:title}}${SEP}{{xesam:artist}}" 2>/dev/null | head -n1)
    if [ -z "$line" ]; then
        out='{"text":"","class":"empty"}'
    else
        IFS="$SEP" read -r status title artist <<< "$line"
        out=$(jq -nc --arg t "$ICON  $title - $artist" --arg c "${status,,}" '{text:$t, class:$c}')
    fi
    [ "$out" = "$last" ] || { last=$out; echo "$out"; }
}

emit
playerctl --follow metadata --format '{{playerName}}{{status}}{{xesam:title}}' 2>/dev/null |
while read -r _; do
    # swallow the burst of events one pause/play produces, then update once
    while read -t 0.1 -r _; do :; done
    emit
done