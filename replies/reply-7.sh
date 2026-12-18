#!/usr/bin/env bash
set -euo pipefail
F="${1:?usage: $0 FILE.canvas}"
NG="${NG:-notegraph}"  # notegraph executable; override with NG=/path/to/notegraph

"$NG" note add "$F" --id plaza --title "Reference build: Marcin Plaza's Z Flip phone" --color 5 --stdin <<'EOF'
Video: "I built my own Phone... because innovation is sad rn", Marcin Plaza, September 2025, about 36 minutes.
He started from broken Galaxy Z Flips (one write-up names the Z Flip 5), cut the phone into its halves, removed the hinge, and joined them with his own sliding linkage.
A BlackBerry-style keyboard connects to the phone as a USB keyboard through a small Arduino (Pro Micro), on a custom PCB.
Getting power from the USB-C port to his own electronics took resistor tuning, so the phone would treat it as a USB device.
The case is CNC-machined aluminium, and he shared the CAD and machining files through PCBWay.
The write-ups I could read are second-hand and disagree on details like the software, so check the video itself for those.
Sources: blog.andreszenteno.com (I built my own phone), dev.to (Recriando smartphones), tildes.net discussion.
EOF

"$NG" link "$F" --from plaza --to "Stock OS with custom launcher" --to-para 1 --label "is the video"
"$NG" link "$F" --from plaza --from-para 1 --to flip-risk --to-para 0 --label "shows it's doable"
"$NG" link "$F" --from plaza --from-para 2 --to keys --to-para 2 --label "same approach"
"$NG" link "$F" --from plaza --from-para 3 --to keys --to-para 5 --label "same USB problem"

"$NG" note add "$F" --id reply-7 --title "Reply 7: the video backs the flip plan" \
  --color 3 --near reply-6 --open --stdin <<'EOF'
The video backs up the flip plan. He split a broken Z Flip into its halves and removed the hinge, which I'd listed as the risky step, and he wired a BlackBerry keyboard in as a USB keyboard, which is the same approach as the keyboard plan.
What he did, and what applies here
EOF
"$NG" link "$F" --from reply-7 --to reply-6 --label then
"$NG" link "$F" --from reply-7 --from-para 1 --to plaza
