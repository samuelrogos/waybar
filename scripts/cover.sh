#!/usr/bin/env bash
# Prints the path of a rounded-corner version of the current track's cover.
CACHE="$HOME/.cache/waybar-cover"
mkdir -p "$CACHE"

IM=$(command -v magick || command -v convert) || exit 0

SIZE=64      # rendered size in px; Waybar scales it down to the module's "size"
RADIUS=14    # corner radius at that size (about 22%); raise for rounder, 32 gives a circle

art=$(playerctl --player=spotify,%any metadata mpris:artUrl 2>/dev/null | head -n1)
case "$art" in
    file://*)
        src="${art#file://}"
        src=$(printf '%b' "${src//%/\\x}")
        ;;
    http://*|https://*)
        src="$CACHE/src-$(printf '%s' "$art" | md5sum | cut -d' ' -f1)"
        if [ ! -s "$src" ]; then
            tmp="$src.tmp.$$"
            curl -fsSL --max-time 5 "$art" -o "$tmp" 2>/dev/null && mv "$tmp" "$src"
            rm -f "$tmp"
        fi
        ;;
    *) exit 0 ;;
esac
[ -s "$src" ] || exit 0

# One output file per source, so a new track gets a new path and GTK can't show a stale image
out="$CACHE/round-$(printf '%s' "$src" | md5sum | cut -d' ' -f1)-$SIZE-$RADIUS.png"

if [ ! -s "$out" ]; then
    "$IM" "$src" -resize ${SIZE}x${SIZE}^ -gravity center -extent ${SIZE}x${SIZE} -alpha set \
        \( -size ${SIZE}x${SIZE} xc:none -fill white \
           -draw "roundrectangle 0,0 $((SIZE-1)),$((SIZE-1)) $RADIUS,$RADIUS" \) \
        -compose DstIn -composite PNG32:"$out" 2>/dev/null
fi

[ -s "$out" ] && echo "$out"