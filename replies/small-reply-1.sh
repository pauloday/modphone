#!/usr/bin/env bash
# Builds small.canvas: how small the module gets once RCS isn't required.
set -euo pipefail
F="${1:?usage: $0 FILE.canvas}"
NG="${NG:-notegraph}"  # notegraph executable; override with NG=/path/to/notegraph

"$NG" note add "$F" --id drop --title "What dropping RCS opens up" --color 5 --stdin <<'EOF'
RCS was the only thing tying a small phone to its stock software. Without it, any phone whose bootloader unlocks can run LineageOS or a generic LineageOS image (a GSI), and you lose nothing you need.
Texts still work as SMS and MMS in any messaging app. Group chats fall back to MMS, and chats with iPhones lose typing indicators, read receipts and full-quality photos.
It also removes the last reason to stay on a Pixel or GrapheneOS, so a Pixel's board no longer sets the smallest size.
It doesn't rule out the flip: a closed Z Flip 6 on stock software is still an option, just no longer the only small one.
Bonus: the Jelly Star's stock software got Android 16 in August 2026, with the July 2026 security patch. So on stock it may keep RCS for now, which corrects the earlier note that it was stuck on Android 13.
Source: unihertz.com (Jelly Star upgrades to Android 16, 31 Aug 2026).
EOF

"$NG" note add "$F" --id ladder --title "Every option by size" --color 5 --stdin <<'EOF'
| option | size (mm) | battery | chip | software without RCS |
|---|---|---|---|---|
| Pixel 8a, screen removed | about 150 × 71 × 6 (my guess) | 4492 mAh | Tensor G3 | GrapheneOS to 2031 |
| Zinwa Q25 | 131 × 72 × 10 | 3000 mAh | Helio G99 | official LineageOS |
| Galaxy Z Flip 6, closed | 85 × 72 × 15 | 4000 mAh | Snapdragon 8 Gen 3 | stock only, updates to 2031 |
| Palm Phone | 97 × 51 × 7.4 | 800 mAh | Snapdragon 435 | Android 8.1, no custom software found |
| Unihertz Jelly 2 | 95 × 49 × 16.5 | 2000 mAh | Helio P60 | unlocks; LineageOS GSI runs |
| Unihertz Jelly Star | 95 × 50 × 19 | 2000 mAh | Helio G99 | stock Android 16; LineageOS GSI if it unlocks |
| Quectel SC200R LTE module (not a phone) | 40.5 × 40.5 × 2.8 | none | Qualcomm quad-core A53 | Quectel's Android build |
| Metalio, for reference | 122 × 71 × 7.8 | 2000 mAh | ESP32-S31 | n/a |
A Jelly is under half the area of the Metalio's back (95 × 50 against 122 × 71), so the whole phone could sit on the back of the reader with room left for the keyboard board.
Sources: cnx-software.com (Jelly 2), notebookcheck.net (Jelly Star), en.wikipedia.org (Palm), quectel.com (SC200R).
EOF

"$NG" note add "$F" --id pick --title "Which small phone?" --color 6 --stdin <<'EOF'
Unihertz Jelly Star (my pick): newest chip, stock Android 16 now and a LineageOS GSI for later. Try unlocking the bootloader the day it arrives, since some units won't unlock.
Unihertz Jelly 2: same size, older and slower, but its bootloader is known to unlock and LineageOS, ArrowOS and other GSIs run on it. The safe fallback.
Palm Phone: the thinnest at 7.4 mm, but an 800 mAh battery, a 2017 chip and no custom software I could find. Skip.
Your own board around an Android LTE module: a 40 mm square is the real floor, but it's new hardware, an old Android and a whole phone design, which is the opposite of upcycling. Only worth it as its own project.
EOF

"$NG" note add "$F" --id keep --title "Keep the Jelly's screen?" --color 6 --stdin <<'EOF'
Keep it: the 3" touchscreen becomes the base screen for calls, texts and the PIN, and nothing gets cut. The module is the phone in a case, about 95 × 50 × 19 mm.
Remove it: saves a few millimetres (my guess: down to about 15 mm thick) and the screen's power, but brings back the screenless problems, PIN entry and booting with no panel, and you'd add the memory LCD instead.
My suggestion: keep it to start. At this size the screen isn't what makes the module big.
EOF

"$NG" note add "$F" --id risks --title "Risks: tiny phones on custom software" --color 2 --stdin <<'EOF'
Calls: generic LineageOS images often fail to register VoLTE, especially on MediaTek phones. Most networks have shut down 3G, so no VoLTE can mean no calls at all. Test calls on your carrier, and stay on stock if they fail.
Bootloader lottery: one Jelly Star owner couldn't unlock theirs at all, and Unihertz couldn't help. Buy where you can return it.
Mobile data on GSIs: owners report locked APN settings, and networking that needs a command to switch on. Fixable, but expect fiddling.
Build quality: owners report dead USB ports and swollen batteries on Jellies. Check a used one's battery isn't bulging.
Battery: 2000 mAh is under half a Pixel's. With the screen mostly off it should still last a day or two, but GPS drains it fast. That's a guess until the battery check runs.
Sources: forum.level1techs.com (Jelly Star LineageOS), knowleaks.netlify.app (Jelly 2 GSIs), wiki.lineageos.org (IMS quirks), fireborn.mataroa.blog (Jelly Star, Nov 2025).
EOF

"$NG" note add "$F" --id steps --title "First steps: small module" --stdin <<'EOF'
- [ ] Buy a used Jelly Star (or Jelly 2) from somewhere that takes returns.
- [ ] Day one: turn on OEM unlocking and try fastboot flashing unlock. Send it back if it won't unlock.
- [ ] Still on stock: put your SIM in, make and take a call, and check VoLTE shows as on.
- [ ] Use it for a normal day with the screen mostly off, then run the battery check.
- [ ] Install Shizuku and try the e-ink link from the Xperia work on it.
- [ ] Only then try a LineageOS GSI, and repeat the call test before trusting it.
EOF

"$NG" log add "$F" --id check --title "Battery check: small phone" --input ./logs/small-phone-check.log \
  --executable --defaults-stdin <<'EOF'
# Plug the phone in with USB debugging on, then click Run, or: sh ./logs/small-phone-check.log
{
  adb shell getprop ro.product.model
  adb shell getprop ro.build.version.release
  adb shell dumpsys battery
  adb shell dumpsys batterystats --charged | grep -iE "discharge|screen off|time on battery|estimated battery capacity" | head -n 40
  exit
} > "$0" 2>&1
EOF

"$NG" link "$F" --from drop --from-para 4 --to pick --to-para 0 --label "keeps RCS for now"
"$NG" link "$F" --from drop --from-para 2 --to ladder --label "so"
"$NG" link "$F" --from pick --from-para 0 --to ladder --to-para 7 --label size
"$NG" link "$F" --from pick --from-para 1 --to ladder --to-para 6 --label size
"$NG" link "$F" --from pick --from-para 3 --to ladder --to-para 8 --label size
"$NG" link "$F" --from pick --from-para 0 --to risks --to-para 1 --label but
"$NG" link "$F" --from keep --to pick --to-para 0 --label then
"$NG" link "$F" --from risks --from-para 0 --to steps --to-para 2 --label "test with"
"$NG" link "$F" --from risks --from-para 1 --to steps --to-para 1 --label "test with"
"$NG" link "$F" --from risks --from-para 4 --to check --label "measure with"
"$NG" link "$F" --from steps --from-para 3 --to check
"$NG" tag "$F" "Open questions" pick keep
"$NG" group add "$F" --label "How small" --kind column ladder pick keep
"$NG" group add "$F" --label "Trying it" --kind column risks steps check

"$NG" note add "$F" --id reply-1 --title "Reply 1: about 95 × 50 mm without RCS" \
  --color 3 --near drop --open --stdin <<'EOF'
Without RCS the module can get down to about 95 × 50 mm, the size of a Unihertz Jelly phone and under half the Metalio's back. Going smaller than that means designing your own board, which stops being upcycling.
What dropping RCS changes
Every option by size
Which small phone to get
Keep or remove its screen?
What could go wrong, mainly calls
First steps
Run the battery check once the phone is set up.
Which country and carrier are you on? Whether calls work on custom software depends on it.
Colours: cyan are facts with sources, purple options, orange risks.
This is a new canvas; main.canvas is unchanged.
EOF
"$NG" link "$F" --from reply-1 --from-para 0 --to ladder --to-para 10
"$NG" link "$F" --from reply-1 --from-para 1 --to drop
"$NG" link "$F" --from reply-1 --from-para 2 --to ladder
"$NG" link "$F" --from reply-1 --from-para 3 --to pick
"$NG" link "$F" --from reply-1 --from-para 4 --to keep
"$NG" link "$F" --from reply-1 --from-para 5 --to risks
"$NG" link "$F" --from reply-1 --from-para 6 --to steps
"$NG" link "$F" --from reply-1 --from-para 7 --to check
"$NG" link "$F" --from reply-1 --from-para 8 --to risks --to-para 0
