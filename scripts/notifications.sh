#!/usr/bin/env bash
# ~/.config/waybar/scripts/notifications.sh
# Outputs Waybar JSON for custom/notifications using uncleared mako notifications.

ICON_BELL=$(printf '\xef\x83\xb3')       # U+F0F3  fa-bell
ICON_DND=$(printf '\xef\x87\xb6')        # U+F1F6  fa-bell-slash

dnd=$(~/.config/eww/scripts/notifs.sh dnd-get 2>/dev/null || echo "false")
count=$(~/.config/eww/scripts/notifs.sh count 2>/dev/null || echo "0")

controls=$'\nLeft-click: Open notifications\nMiddle-click: Do Not Disturb\nRight-click: Clear all'

if [ "$dnd" = "true" ]; then
    text="<span size='130%'>${ICON_DND}</span>"
    cls="dnd"
    header="Do Not Disturb"
elif [ "${count:-0}" -gt 0 ]; then
    text="<span size='130%'>${ICON_BELL}</span>  ${count}"
    cls="active"
    header="${count} unread notification(s)"
else
    text="<span size='130%'>${ICON_BELL}</span>"
    cls="normal"
    header="No unread notifications"
fi

jq -nc --arg t "$text" --arg c "$cls" --arg tip "${header}${controls}" '{text: $t, class: $c, tooltip: $tip}'
