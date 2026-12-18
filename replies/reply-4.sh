#!/usr/bin/env bash
set -euo pipefail
F="${1:?usage: $0 FILE.canvas}"
NG="${NG:-notegraph}"  # notegraph executable; override with NG=/path/to/notegraph

"$NG" note add "$F" --id size-fix --title "Correction: the board is phone-sized" --color 2 --stdin <<'EOF'
I had the layout wrong. On the Pixel 8 and 9 the main board is one piece wrapped around the battery, and on the 9a even the USB-C port is soldered onto it. It can't be cut down, and a smaller battery doesn't shrink it.
The Folds don't escape this: iFixit describes the 9 Pro Fold board snaking around one battery and down to the USB-C board.
So with any GrapheneOS phone the footprint floor is about the phone's own: around 150 × 71 mm. That's already the Metalio's width; it's about 30 mm longer.
What you can still save is thickness. Dropping the display, cover glass and the frame's screen ledge should leave a slab of board and battery noticeably under the phone's 8.9 mm. My guess is around 6 mm; measure it on the broken donor.
Source: ifixit.com (Pixel 9 Pro Fold teardown), 9to5google.com (Pixel 9a teardown).
EOF

"$NG" note add "$F" --id size-q --title "Small, or GrapheneOS?" --color 6 --stdin <<'EOF'
Keep GrapheneOS and accept the phone's footprint: a thin slab the length of a phone, with the e-ink on one face making one unified module.
Go smaller and give up GrapheneOS: find a compact phone with a small board and LineageOS support, or an unlocked bootloader. I'd need to research which ones exist and still get updates.
Wait: GrapheneOS's Motorola support arrives in 2027, and that may bring other board layouts. Unknown for now.
EOF

"$NG" link "$F" --from size-fix --to size --label corrects
"$NG" link "$F" --from size-fix --from-para 0 --to "Phone board pick" --to-para 0 --label "you were right"
"$NG" link "$F" --from size-fix --from-para 2 --to "note dump" --to-para 5
"$NG" link "$F" --from size-q --to size-fix
"$NG" link "$F" --from size-q --from-para 0 --to "screen attachment" --to-para 1 --label "fits"
"$NG" tag "$F" "Open questions" size-q
"$NG" group add "$F" --label "Size, corrected" --kind column size-fix size-q

"$NG" note add "$F" --id reply-4 --title "Reply 4: no stacking, size means a trade-off" \
  --color 3 --near reply-3 --open --stdin <<'EOF'
You're right: the Pixel 8 and 9 main board wraps the battery and is about the phone's size, so my stacking idea doesn't work. With GrapheneOS, a phone-length footprint is the floor; the saving is thickness.
The correction, and what's still possible
Which matters more: small size, or GrapheneOS?
Orange still means risks, and this one replaces my earlier size plan.
EOF
"$NG" link "$F" --from reply-4 --to reply-3 --label then
"$NG" link "$F" --from reply-4 --from-para 1 --to size-fix
"$NG" link "$F" --from reply-4 --from-para 2 --to size-q
"$NG" link "$F" --from reply-4 --from-para 3 --to size
