# Terminal demo of shopify-email-syncer, for social posts.
#
#   vhs demo/demo.tape     (run from the repo root)
#
# Store-touching runs go through demo/replay.mjs, which replays the real
# tool's output against a fake Admin built by demo/setup.sh: a live run needs
# a logged-in Chrome and a real store, neither of which a recording can show.

Output demo/out/shopify-email-syncer.mp4
Output demo/out/shopify-email-syncer.gif

Require bat
Require eza
Require git
Require node

Set Shell "bash"
Set FontFamily "Menlo"
Set FontSize 22
Set LineHeight 1.25
Set Width 1920
Set Height 1080
Set Padding 36
Set Margin 44
Set MarginFill "#5DBEFD"
Set WindowBar Colorful
Set WindowBarSize 44
Set BorderRadius 14
Set TypingSpeed 35ms
Set Framerate 30
Set CursorBlink false
# Nebulab palette: Black background, Cyan and Yellow accents, Grey for muted text.
Set Theme { "name": "Nebulab", "background": "#151515", "foreground": "#FFFFFF", "cursor": "#FEF135", "selection": "#252525", "black": "#252525", "red": "#FF6B6B", "green": "#7EE2A8", "yellow": "#FEF135", "blue": "#5DBEFD", "magenta": "#C3A6FF", "cyan": "#5DBEFD", "white": "#E6E6E6", "brightBlack": "#A4A4A4", "brightRed": "#FF8A8A", "brightGreen": "#9BF0BF", "brightYellow": "#FFF68A", "brightBlue": "#8DD1FE", "brightMagenta": "#D7C2FF", "brightCyan": "#8DD1FE", "brightWhite": "#FFFFFF" }

Hide
Type "demo/setup.sh && cd demo/.workspace/northwind-emails" Enter
Type `export PATH="$PWD/../bin:$PATH" DEMO_ADMIN="$PWD/../admin" BAT_THEME=ansi GIT_PAGER=cat` Enter
Type `alias caption=../../caption.sh banner=../../banner.sh` Enter
Type `PS1='\[\e[38;2;93;190;253m\]northwind-emails\[\e[38;2;164;164;164m\] (main)\[\e[38;2;254;241;53m\] ❯ \[\e[0m\]' PS2='    '` Enter
Type "clear && banner" Enter
Sleep 500ms
Show
Sleep 4s

# 1. The templates live in git.
Hide
Type "caption 1/4 'Notification emails, in git' 'Shopify only lets you edit them by hand in Admin. We keep them as files.'" Enter
Sleep 300ms
Show
Sleep 1.5s
Type "eza --tree emails" Enter
Sleep 2s
Type "bat -l html --paging=never -r 1:12 emails/order-confirmation.liquid" Enter
Sleep 4.5s
Hide
Type "caption 1/4 'Notification emails, in git' 'The subject rides along in the header comment. Here is a change waiting to go out:'" Enter
Sleep 300ms
Show
Sleep 1.5s
Type "git diff" Enter
Sleep 4.5s

# 2. Drift check: compares everything, changes nothing.
Hide
Type "caption 2/4 'Drift check' '--dry-run reads every template from Admin and compares it. It never edits, never saves.'" Enter
Sleep 300ms
Show
Sleep 1.5s
Type "shopify-email-syncer --store northwind --templates ./emails --dry-run" Enter
Wait+Screen@30s /Dry run:/
Sleep 5s

# 3. Push, verified against the server, and send test emails.
Hide
Type "caption 3/4 'Push' 'Our edit, plus the subject someone retyped in Admin: the repo wins. Test emails go to my inbox.'" Enter
Sleep 300ms
Show
Sleep 1.5s
Type "shopify-email-syncer --store northwind --templates ./emails \" Enter
Type "  --only order_confirmation,shipping_confirmation --send-test" Enter
Wait+Screen@30s /Test emails:/
Sleep 4s

# 4. Back in sync.
Hide
Type "caption 4/4 'Verified' 'Every save is re-read from the server after a reload. One more drift check:'" Enter
Sleep 300ms
Show
Sleep 1.5s
Type "shopify-email-syncer --store northwind --templates ./emails --dry-run" Enter
Wait+Screen@30s /Dry run:/
Sleep 4s

Hide
Type "clear && banner" Enter
Sleep 300ms
Show
Sleep 5s
