#!/usr/bin/env bash
# ~/.config/waybar/scripts/cpu.sh
# Prints CPU usage as the bar text and CPU temperature as the hover tooltip (JSON for waybar).

INTERVAL=2

# Find the CPU temperature sensor (Intel: coretemp, AMD: k10temp)
temp_file=""
for h in /sys/class/hwmon/hwmon*; do
    case "$(cat "$h/name" 2>/dev/null)" in
        coretemp|k10temp) temp_file="$h/temp1_input"; break ;;
    esac
done

read_stat() { awk '/^cpu / { print $2+$3+$4+$5+$6+$7+$8, $5+$6 }' /proc/stat; }

read -r t1 i1 < <(read_stat)
while :; do
    sleep "$INTERVAL"
    read -r t2 i2 < <(read_stat)
    dt=$((t2 - t1)); di=$((i2 - i1))
    usage=0
    [ "$dt" -gt 0 ] && usage=$(( 100 * (dt - di) / dt ))
    t1=$t2; i1=$i2

    if [ -n "$temp_file" ] && [ -r "$temp_file" ]; then
        tip="Temperature: $(( $(<"$temp_file") / 1000 ))°C"
    else
        tip="Temperature unavailable"
    fi

    printf '{"text":"%d%%","tooltip":"%s"}\n' "$usage" "$tip"
done