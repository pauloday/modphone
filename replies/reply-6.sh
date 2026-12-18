#!/usr/bin/env bash
set -euo pipefail
F="${1:?usage: $0 FILE.canvas}"
NG="${NG:-notegraph}"  # notegraph executable; override with NG=/path/to/notegraph

"$NG" note add "$F" --id flip --title "Flip phones on stock software" --color 5 --stdin <<'EOF'
Agreed on stock plus a custom launcher. The project's own parts (the launchers, the e-ink link, the keyboard) all run on stock Android through Shizuku, with no unlock. Stock also keeps RCS working, which settles the RCS-or-updates question.
Flips are the folding phones that get small. Folded, a Galaxy Z Flip 6 is about 85 × 72 × 15 mm and a Razr 2025 about 88 × 74 × 16 mm: the Metalio's width, and over 30 mm shorter.
Book-style folds like the Pixel Fold are phone-sized when closed, so they don't help. Flips are about half that.
Flip teardowns generally show the board and a small battery in the top half, the main battery and USB-C in the bottom, with flex cables through the hinge. So the module is the closed phone: keep both halves, remove or ignore the inner screen. I haven't confirmed the exact layout for each model.
The cover screen comes with it: a small screen for calls, texts, widgets and PIN entry, so it can be the base screen to start with. It's AMOLED, so it draws more than a memory LCD, but only while lit.
A cracked inner screen is the most common flip failure, so cheap donors are easy to find. Owners already use them closed on the cover screen alone, which also suggests the phone is fine without its main panel.
EOF

"$NG" note add "$F" --id flip-q --title "Which flip?" --color 6 --stdin <<'EOF'
Galaxy Z Flip 6 (my pick): 7 years of Android and security updates from its 2024 launch, so into 2031. The cover screen runs widgets, and full apps through Samsung's Good Lock.
Razr 2025 or Razr+ 2025: the cover screen runs any app without extra tools, but only three Android updates (to 18) and four years of security patches.
Older flips (Z Flip 5, Razr 2023/2024): cheapest, with less time left on updates.
Sources: samsung.com (Z Flip6 update support), androidcentral.com (Razr 2025 updates).
EOF

"$NG" note add "$F" --id flip-risk --title "Risks: flip as the module" --color 2 --stdin <<'EOF'
Simplest build keeps the hinge and just keeps the phone shut. Removing the hinge to re-join the halves flat means re-routing the flex cables, which is delicate work. Leave that for later.
US Samsung phones can't unlock the bootloader, so stock is the only software for the phone's life. When updates end, that's the end.
What the cover screen can run depends on Samsung's and Motorola's software, and it has changed between versions.
The antennas are in the frames of both halves, the same as with any phone.
EOF

"$NG" link "$F" --from flip --to "Stock OS with custom launcher" --label answers
"$NG" link "$F" --from flip --from-para 0 --to small-q --label "settles"
"$NG" link "$F" --from flip --from-para 2 --to "fold footprint" --label answers
"$NG" link "$F" --from flip --from-para 4 --to lcd --label "stands in for"
"$NG" link "$F" --from flip --from-para 5 --to risks --to-para 0 --label "eases"
"$NG" link "$F" --from flip-q --to flip
"$NG" link "$F" --from flip-risk --to flip
"$NG" tag "$F" "Open questions" flip-q
"$NG" group add "$F" --label "Flip phone module" --kind column flip flip-q flip-risk

"$NG" note add "$F" --id reply-6 --title "Reply 6: a closed flip phone is the small module" \
  --color 3 --near reply-5 --open --stdin <<'EOF'
Your stock-plus-launcher idea works, and it makes flips the best route to small: a closed Galaxy Z Flip 6 is about 85 × 72 mm, keeps RCS, and gets updates into 2031. Its cover screen can be the base screen to start with.
Why flips, and how the module would work
Which flip to get
What could go wrong
I couldn't open the YouTube video: the fetch service was rate-limited, not the site. A title or summary would let me look into it.
EOF
"$NG" link "$F" --from reply-6 --to reply-5 --label then
"$NG" link "$F" --from reply-6 --from-para 0 --to "Stock OS with custom launcher"
"$NG" link "$F" --from reply-6 --from-para 1 --to flip
"$NG" link "$F" --from reply-6 --from-para 2 --to flip-q
"$NG" link "$F" --from reply-6 --from-para 3 --to flip-risk
"$NG" link "$F" --from reply-6 --from-para 4 --to "Stock OS with custom launcher" --to-para 1
