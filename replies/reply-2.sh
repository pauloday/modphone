#!/usr/bin/env bash
set -euo pipefail
F="${1:?usage: $0 FILE.canvas}"
NG="${NG:-notegraph}"  # notegraph executable; override with NG=/path/to/notegraph

"$NG" note add "$F" --id size --title "Making it smaller" --stdin <<'EOF'
Most of a Pixel's footprint is battery, not board. The main logic board sits at the top, the battery fills the middle, and a small sub-board with the USB-C port sits at the bottom on a flex cable.
So the size is mostly set by the battery you choose. With no big display to feed, a cell around half the size might still last days; the battery baseline will tell.
A pager layout: main board, the USB-C sub-board moved next to it on its flex (or an extension), and a smaller pouch cell stacked under the board. My rough guess is nearer 75 × 90 mm than the phone's 72 × 150, but measure the bare board on the broken donor before designing around it.
Unknown: whether the phone accepts a different battery cell. Test that early on the broken donor, since the whole size plan depends on it.
EOF

"$NG" note add "$F" --id folds --title "Folds, RCS and other brands" --color 5 --stdin <<'EOF'
Folds don't shrink the footprint: folded they're normal-phone size (Pixel 10 Pro Fold: 155 × 76 × 10 mm), the battery is split across both halves, and there are two screens and a hinge to deal with.
Where folds do help: broken inner screens are common, so cheap cracked units are easy to find, and GrapheneOS supports them.
RCS doesn't force GrapheneOS: Google Messages does RCS on most stock Android phones. On GrapheneOS it works today through sandboxed Google Play, and GrapheneOS showed its own RCS app in November 2026.
Other brands: Fairphone is built for repair and lets you unlock the bootloader; the Motorola Signature 27 is due to be the first non-Pixel with official GrapheneOS, expected 2027. US Samsung phones can't unlock their bootloader.
My suggestion: stay with a Pixel. Which model matters less for size than the battery does.
Sources: ifixit.com (Pixel 10 Pro Fold), 9to5google.com (GrapheneOS RCS, Nov 2026), privacyguides.org (Motorola Signature 27).
EOF

"$NG" note add "$F" --id buy --title "Buying the broken donor" --color 2 --stdin <<'EOF'
Buy an unlocked Pixel, not a Verizon one: Verizon Pixels can't unlock the bootloader, so they can't run GrapheneOS.
Installing GrapheneOS needs OEM unlocking turned on in Settings, which needs a usable screen. Easiest is a cracked unit whose touch still works.
If the screen is fully dead: a Pixel 8 or newer can show its screen on a USB-C monitor, and with a USB-C hub, mouse and keyboard you should be able to get through setup that way. I haven't confirmed that works during first-time setup.
A dead-screen unit also tests the biggest risk early: whether the phone runs happily without a working panel.
EOF

"$NG" note add "$F" --id start --title "Metalio display: build it on the backup phone" --stdin <<'EOF'
Yes, this works on the backup phone. The phone side needs Android 11 or newer (for Shizuku without root) and USB host support, which most phones have.
- [ ] Build and flash the Metalio's stock firmware from source, to prove the toolchain.
- [ ] Add a test mode to the firmware: a computer sends an image over USB and the reader shows it.
- [ ] Phone app mirrors its own screen to the reader over USB. Simplest first win.
- [ ] Switch to a separate virtual display running an e-ink launcher (through Shizuku), and send touches back.
- [ ] Add Wi-Fi as a second link using the same frame format. Bluetooth LE is too slow for whole frames.
EOF

"$NG" link "$F" --from size --from-para 0 --to "Phone board pick" --to-para 0 --label answers
"$NG" link "$F" --from size --from-para 1 --to power --to-para 1 --label "depends on"
"$NG" link "$F" --from size --from-para 3 --to buy --label "test on"
"$NG" link "$F" --from folds --to "Phone board pick" --to-para 1 --label answers
"$NG" link "$F" --from buy --to "where I'm at" --label for
"$NG" link "$F" --from buy --from-para 3 --to risks --to-para 0 --label tests
"$NG" link "$F" --from start --from-para 0 --to "where I'm at" --label answers
"$NG" link "$F" --from start --from-para 3 --to eink-link
"$NG" link "$F" --from start --from-para 5 --to "screen attachment" --label "wireless part"

"$NG" group add "$F" --label "Board and size" --kind column size folds
"$NG" group add "$F" --label "Next steps" --kind column buy start

"$NG" note add "$F" --id reply-2 --title "Reply 2: battery sets the size, start on the backup phone" \
  --color 3 --near reply-1 --open --stdin <<'EOF'
The board isn't what makes the phone big: the battery is. A smaller battery stacked under the board is the way to get well under phone size, and folds don't help with that. You can build the whole Metalio display side on your backup phone now.
How to get it smaller
Folds, RCS and other brands
What to watch for when buying the broken donor
The Metalio steps, in order, on the backup phone
USB-C first, then Wi-Fi, fits: the Metalio's USB-C already carries data (it shows up as a USB disk), so the phone can drive it as a USB host.
Repurposing the frame for antennas is fine. Check signal strength before and after cutting, so you know what the change cost.
Which phone is the backup, and which Android version? That decides whether Shizuku works on it as is.
Orange is still risks, and cyan is researched facts with sources.
EOF
"$NG" link "$F" --from reply-2 --to reply-1 --label then
"$NG" link "$F" --from reply-2 --from-para 0 --to "Phone board pick"
"$NG" link "$F" --from reply-2 --from-para 1 --to size
"$NG" link "$F" --from reply-2 --from-para 2 --to folds
"$NG" link "$F" --from reply-2 --from-para 3 --to buy
"$NG" link "$F" --from reply-2 --from-para 4 --to start
"$NG" link "$F" --from reply-2 --from-para 5 --to "screen attachment"
"$NG" link "$F" --from reply-2 --from-para 6 --to antenna
"$NG" link "$F" --from reply-2 --from-para 7 --to "where I'm at"

"$NG" note color "$F" "Phone board pick" 4
"$NG" note color "$F" "where I'm at" 4
