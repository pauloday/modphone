#!/usr/bin/env bash
set -euo pipefail
F="${1:?usage: $0 FILE.canvas}"
NG="${NG:-notegraph}"  # notegraph executable; override with NG=/path/to/notegraph

"$NG" note add "$F" --id small --title "Small donor phones" --color 5 --stdin <<'EOF'
| phone | size (mm) | battery | chip | software |
|---|---|---|---|---|
| Unihertz Jelly Star | 95 × 50 × 19 | 2000 mAh | Helio G99 | Android 13, no more updates; LineageOS GSI runs |
| Zinwa Q25 (rebuilt BlackBerry Classic) | 131 × 72 × 10 | 3000 mAh | Helio G99 | Android 14 with security patches; official LineageOS 23.2 |
| Pixel 8a, for comparison | 152 × 73 × 9 | 4492 mAh | Tensor G3 | GrapheneOS to 2031 |
Jelly Star is the one that actually gets small: the whole phone is smaller than the Metalio, so its board must be too. Weak points: no more Android updates, and one owner in 2026 found their unit wouldn't unlock the bootloader.
Zinwa Q25 has a real keyboard built in and the best software support of the small options, and the DIY kit upcycles an old BlackBerry Classic. But it's barely shorter than a Pixel; its board size isn't published.
Tiny Qin keypad phones (F21 Pro, F22 Pro) can be unlocked and run community builds, but have old Android and slow chips. I'd skip them.
Sources: notebookcheck.net (Jelly Star), forum.level1techs.com (Jelly Star LineageOS thread), en.wikipedia.org (Zinwa Q25), wiki.lineageos.org (Q25), kaveet.github.io (Qin F21 Pro).
EOF

"$NG" note add "$F" --id rcs-risk --title "Risk: RCS on custom software" --color 2 --stdin <<'EOF'
Google Messages silently drops RCS on phones that fail Google's Play Integrity check, which rooted phones and custom ROMs usually do. This has been the case since 2024, with no announced change.
So on a small phone, LineageOS likely costs you RCS. Keeping the stock software keeps RCS, but means few or no updates.
GrapheneOS is the exception people report RCS working on, which is the Pixel's real advantage here.
Source: androidauthority.com (Google Messages RCS on custom ROMs, Aug 2025).
EOF

"$NG" note add "$F" --id small-q --title "Small phone: RCS or updates?" --color 6 --stdin <<'EOF'
Jelly Star on stock Android: smallest, RCS works, but stuck on Android 13 with no updates. Fine for a prototype, risky as a daily phone.
Zinwa Q25 on stock Android: keyboard built in, RCS works, security patches for now, and LineageOS available later if you're willing to lose RCS.
Pixel after all: phone-length but thin, GrapheneOS and RCS for years.
EOF

"$NG" link "$F" --from small --to size-q --to-para 1 --label answers
"$NG" link "$F" --from small --from-para 6 --to "I/O" --label "has a keyboard"
"$NG" link "$F" --from rcs-risk --to "Phone board pick" --to-para 1 --label "about RCS"
"$NG" link "$F" --from rcs-risk --from-para 2 --to folds --to-para 2
"$NG" link "$F" --from small-q --to small
"$NG" link "$F" --from small-q --from-para 0 --to rcs-risk --label but
"$NG" tag "$F" "Open questions" small-q
"$NG" group add "$F" --label "Going smaller" --kind column small rcs-risk small-q

"$NG" note add "$F" --id reply-5 --title "Reply 5: small phones cost RCS or updates" \
  --color 3 --near reply-4 --open --stdin <<'EOF'
The Unihertz Jelly Star is the only real option that gets much smaller: the whole phone is 95 × 50 mm. The catch with any small phone is software: custom ROMs usually lose RCS, and the stock software gets few or no updates.
The small phones compared
Why custom software costs RCS
Which do you want to give up on a small phone: RCS, or updates?
Either way, the display and keyboard work continues on the Xperia unchanged.
EOF
"$NG" link "$F" --from reply-5 --to reply-4 --label then
"$NG" link "$F" --from reply-5 --from-para 0 --to size-q
"$NG" link "$F" --from reply-5 --from-para 1 --to small
"$NG" link "$F" --from reply-5 --from-para 2 --to rcs-risk
"$NG" link "$F" --from reply-5 --from-para 3 --to small-q
"$NG" link "$F" --from reply-5 --from-para 4 --to start
