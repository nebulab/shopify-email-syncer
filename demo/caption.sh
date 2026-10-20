#!/usr/bin/env bash
# caption.sh <step> <title> <subtitle>: a chapter caption for the VHS demo, in
# Nebulab yellow/cyan/grey. Clears the screen first, its own command line
# included, so only the caption shows on screen.
pill=$'\e[48;2;254;241;53m\e[38;2;21;21;21m\e[1m'
c=$'\e[38;2;93;190;253m\e[1m'; g=$'\e[38;2;164;164;164m'; r=$'\e[0m'
printf '\e[H\e[2J\e[3J'
printf '%s %s %s  %s%s%s\n' "$pill" "$1" "$r" "$c" "$2" "$r"
printf '%s%s%s\n\n' "$g" "$3" "$r"
