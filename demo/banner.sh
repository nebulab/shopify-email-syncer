#!/usr/bin/env bash
# Title card for the VHS demo, in Nebulab cyan/yellow.
c=$'\e[38;2;93;190;253m'; y=$'\e[38;2;254;241;53m'; g=$'\e[38;2;164;164;164m'; b=$'\e[1m'; r=$'\e[0m'
printf '\n\n'
printf '   %s%s◆ shopify-email-syncer%s\n\n' "$c" "$b" "$r"
printf '   %sYour Shopify notification emails, versioned in git.%s\n' "$b" "$r"
printf '   %sNo API for them? We drive the Admin editor, and verify every save.%s\n\n' "$g" "$r"
printf '   %s$%s npx github:nebulab/shopify-email-syncer\n\n' "$y" "$r"
