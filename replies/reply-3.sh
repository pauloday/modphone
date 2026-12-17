#!/usr/bin/env bash
set -euo pipefail
F="${1:?usage: $0 FILE.canvas}"
NG="${NG:-notegraph}"  # notegraph executable; override with NG=/path/to/notegraph

"$NG" note add "$F" --id keys --title "Keypad and keyboard" --stdin <<'EOF'
A keyboard fixes the hardest screenless problem: after a reboot you can type the PIN blind and press Enter, since Android's lock screen takes a USB keyboard.
Wire it rather than use Bluetooth: Bluetooth may not be up before the first unlock after a reboot.
Ready-made option: BlackBerry Q20 keyboard boards with an RP2040 and an optical trackpad, which show up as a USB keyboard and mouse with no app (Solder Party BB Q20, open firmware i2c_puppet; others sell similar boards on Tindie, and KeebDeck Basic is its successor).
The trackpad gives a pointer too, so the same keyboard works with the e-ink or any other screen attached.
Smaller option: a 3×4 number pad wired to the LCD's microcontroller. Enough for PINs, dialling and T9, but no full typing.
The phone has one USB-C port, and the keyboard, LCD and e-ink all want it. Plan one small board in the pager (an RP2040, say) that drives the LCD, reads the keys and looks like one USB device to the phone, plus a hub chip for the e-ink port and charging.
Sources: pimoroni.com and tindie.com (BB Q20 keyboard), github.com/solderparty/i2c_puppet.
EOF

"$NG" note add "$F" --id xperia --title "Backup phone: Xperia 5 III" --stdin <<'EOF'
Good fit for the display work: it shipped with Android 11 and Sony updated it to 13, USB host works, and Shizuku runs through wireless debugging without root.
LineageOS supports it (currently 23.2, Android 16) if you want a newer Android on it later. Not needed to start.
First test on it: reboot, then type the PIN on a USB keyboard without touching the screen. If that works, a keyboard settles the unlock problem.
Source: wiki.lineageos.org (pdx214).
EOF

"$NG" link "$F" --from keys --to "I/O" --label answers
"$NG" link "$F" --from keys --from-para 0 --to risks --to-para 1 --label solves
"$NG" link "$F" --from keys --from-para 5 --to lcd --label "same board"
"$NG" link "$F" --from xperia --from-para 0 --to start --to-para 0 --label runs
"$NG" link "$F" --from xperia --from-para 2 --to keys --label tests
"$NG" note color "$F" keys 5
"$NG" note color "$F" xperia 5

"$NG" group add "$F" --label "Input and backup phone" --kind column keys xperia

"$NG" note add "$F" --id reply-3 --title "Reply 3: a keyboard also solves the PIN" \
  --color 3 --near reply-2 --open --stdin <<'EOF'
Adding a keyboard is a good call. It also lets you type the PIN after a reboot with no screen, so it moves up the plan. A BlackBerry-style keyboard board with a trackpad works with Android with no app, and can drive the e-ink too.
Keypad and keyboard options, and the one-USB-port problem
The Xperia 5 III is fine for building the display software
Try this on the Xperia first: reboot it and enter the PIN on a USB keyboard without touching the screen.
EOF
"$NG" link "$F" --from reply-3 --to reply-2 --label then
"$NG" link "$F" --from reply-3 --from-para 0 --to "I/O"
"$NG" link "$F" --from reply-3 --from-para 1 --to keys
"$NG" link "$F" --from reply-3 --from-para 2 --to xperia
"$NG" link "$F" --from reply-3 --from-para 3 --to risks --to-para 1
"$NG" note color "$F" "Phone board pick" none
"$NG" note color "$F" "where I'm at" none
