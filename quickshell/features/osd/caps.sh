#!/usr/bin/env bash

last=
while :; do
    on=0
    for led in /sys/class/leds/*::capslock/brightness; do
        read -r value 2>/dev/null < "$led" && [ "$value" != 0 ] && on=1
    done 2>/dev/null
    [ "$on" = "$last" ] || echo "$on"
    last=$on
    read -r -t "$1"
    [ $? -gt 128 ] || exit 0
done
