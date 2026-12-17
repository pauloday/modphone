#!/usr/bin/env bash
set -euo pipefail
F="${1:?usage: $0 FILE.canvas}"
NG="${NG:-notegraph}"  # notegraph executable; override with NG=/path/to/notegraph

# What the e-ink reader actually is (cyan: researched facts with sources).
"$NG" note add "$F" --id metalio --title "Metalio EINK4 Plus: what it really is" --color 5 --stdin <<'EOF'
It is not an Android device. It runs an ESP32-S31 microcontroller (200 MHz, 16 MB flash, PSRAM), so it can't run apps or a launcher itself.
That still fits your design: make it a dumb display. The phone draws the e-ink UI and sends finished frames; the reader only puts pixels on the panel and sends touches back.
In its favour: open MIT-licensed firmware (CloudZao/Metalio-E-INK4-Plus on GitHub, built with ESP-IDF, panel driven by the open EPDiy library), capacitive touch, high-speed USB, Wi-Fi and Bluetooth.
Panel 4.7" 1216×684 (297 ppi) with frontlight, 2000 mAh battery, 122 × 71 × 7.8 mm, about 110 g, about $110.
It has no DisplayPort or HDMI input, so the Pixel's built-in "external monitor" output can't drive it directly.
Sources: circuitdigest.com (Metalio E-Ink4 Plus open-source e-reader on ESP32-S31), comparisontabl.es (Metalio E Ink 4 Plus), blog.the-ebook-reader.com.
EOF

# How the phone drives it.
"$NG" note add "$F" --id eink-link --title "How the phone drives the e-ink" --stdin <<'EOF'
Phone side: an app creates an Android virtual display at the panel's size (684×1216 portrait), runs an e-ink launcher on it, and reads each frame it draws.
Letting other apps open on that virtual display needs shell-level permission. Shizuku gives that without root; the SideScreen app and scrcpy's --new-display already work this way.
Frames get reduced to 16 greys or black and white, and only changed rectangles are sent. A full black-and-white frame is about 100 KB, which is nothing over USB.
Reader side: new firmware that receives rectangles, picks the refresh mode (fast partial vs full clear to remove ghosting), and sends touch events back for the phone to inject.
Start over a USB-C cable: fastest, simplest, and the same cable can carry power from the phone. Wireless (BLE or Wi-Fi) can come later.
EOF

# Option notes are purple.
"$NG" note add "$F" --id eink-q --title "How should the e-ink attach?" --color 6 --stdin <<'EOF'
Cable or pogo-pin connector: power and data in one, fast refreshes, no radio cost. Reader can run with its own battery removed or as a backup.
Wireless (BLE or Wi-Fi) with its own battery: you can use the reader without the phone in hand, but every refresh costs radio power on both ends and it is slower.
Both: cable when docked to the module, wireless when apart. Most work, build it last.
EOF

"$NG" note add "$F" --id donor --title "Which phone board?" --color 6 --stdin <<'EOF'
Pixel 8a (my pick): GrapheneOS support until at least May 2031, USB-C display output works, 4492 mAh, cheap used.
Pixel 9a: support until April 2032 and 5100 mAh, but costs more used.
Pixel 6a or 7a: cheapest, but support ends July 2027 and May 2028, too soon for a build meant to last.
Buy cracked-screen units where you can: the screen is the part you're removing anyway, which fits the upcycle goal.
LineageOS would open up other phones (Fairphone is designed to be repaired), but GrapheneOS stays Pixel-only until its Motorola partnership ships, expected 2027.
Source: grapheneos.org FAQ, device support table.
EOF

# Risks are orange.
"$NG" note add "$F" --id risks --title "Risks: removing the screen" --color 2 --stdin <<'EOF'
Booting with no panel: I couldn't confirm that a Pixel boots and keeps a working display stack with the panel unplugged. Test on a second, cracked donor before cutting anything.
Unlocking: after a reboot GrapheneOS needs the PIN before anything decrypts. With no screen you need another way in, like the e-ink working at the lock screen or a pre-authorised USB debugging link.
On Pixels the fingerprint, proximity and light sensors sit under or with the display. Expect to lose fingerprint unlock and in-call proximity.
The antennas are segments of the metal frame. Cutting or replacing the frame will ruin cell and GPS reception, so plan to keep the frame.
Size: the battery covers most of the phone's footprint, so dropping the screen mainly saves 1 to 2 mm of thickness. Getting near the Metalio's footprint means stacking the board over the battery (a thicker, shorter pager) or a smaller battery, which works against battery life.
Heat: the display assembly helps spread heat. The case has to take that job over.
EOF

"$NG" note add "$F" --id power --title "Battery life: where the power goes" --stdin <<'EOF'
Your read is right: with the display off, a phone mostly pays for the modem, Wi-Fi and Bluetooth scanning, and background apps.
Rough guess, not measured: a Pixel 8a on GrapheneOS idles at around 1% an hour with the screen off, so 3 to 5 days of standby. Pixel modems have a reputation for weaker idle efficiency than Qualcomm's. The phone check will give a real number.
Biggest levers: few background apps, LTE only, Wi-Fi off when away, and the e-ink link idle unless it is in use.
Charging the reader from the phone moves power around but doesn't add any. Powering it only while in use keeps the phone's standby long.
EOF

"$NG" log add "$F" --id phone-check --title "Phone check: battery baseline" \
  --input ./logs/phone-check.log --executable --defaults-stdin <<'EOF'
# Plug the phone in with USB debugging on, then click Run, or: sh ./logs/phone-check.log
{
  adb shell getprop ro.product.model
  adb shell getprop ro.build.version.incremental
  adb shell dumpsys battery
  adb shell dumpsys batterystats --charged | grep -iE "discharge|screen off|time on battery|estimated battery capacity" | head -n 40
  exit
} > "$0" 2>&1
EOF

"$NG" note add "$F" --id lcd --title "Base LCD and buttons" --stdin <<'EOF'
Use a Sharp Memory LCD (for example the 2.7" 400×240 LS027B7DH01): reflective, readable in sun, and it holds an image on microwatts. It can show widgets, which a character LCD can't.
Drive it from a small microcontroller: an nRF52840 over Bluetooth LE, or an RP2040 over USB. A phone app pushes widget images and text; the board sends button presses back.
With no touchscreen, calls and texts need physical buttons: answer and hang up, up, down, select.
Try the feel with no hardware work: a Bangle.js 2 watch has a Sharp Memory LCD and an nRF52840, is open source, and handles calls, texts and notifications through Gadgetbridge.
EOF

"$NG" note add "$F" --id plan --title "Plan: phases" --stdin <<'EOF'
Phase 0, software on a whole phone: GrapheneOS donor, battery baseline, e-ink launcher prototyped on a virtual display.
Phase 1, e-ink link: custom Metalio firmware that shows frames from USB and returns touches, plus the phone app that streams to it. Phone still intact.
Phase 2, LCD and buttons on a dev board, with a phone app for calls, texts and widgets.
Phase 3, screenless: on a second cracked donor, test booting with the panel unplugged and solve PIN entry, then remove the panel and keep the frame.
Phase 4, enclosure: a 3D-printed case around frame, board and battery with the LCD, buttons and USB-C. Then look at shrinking it with a stacked layout.
Phase 5, colour screen: any USB-C portable monitor already works with a Pixel 8 or newer through desktop mode, so this needs little custom work.
EOF

"$NG" note add "$F" --id steps --title "First steps" --stdin <<'EOF'
- [ ] Get a working used Pixel 8a (or 9a).
- [ ] Install GrapheneOS with its web installer, then turn on developer options and USB debugging.
- [ ] Use it normally for a day with the screen mostly off, then run the phone check.
- [ ] Install Shizuku and SideScreen, and check apps open on a virtual display under GrapheneOS.
- [ ] On a computer, run scrcpy --new-display=684x1216/300 to try minimal launchers (Olauncher, for example) at the reader's exact size.
- [ ] Order the Metalio EINK4 Plus, then build and flash its stock firmware from source to prove the toolchain before changing anything.
EOF

# Plan wiring.
"$NG" link "$F" --from plan --from-para 0 --to steps --label "starts with"
"$NG" link "$F" --from plan --from-para 1 --to eink-link
"$NG" link "$F" --from plan --from-para 2 --to lcd
"$NG" link "$F" --from plan --from-para 3 --to risks
"$NG" link "$F" --from plan --from-para 5 --to "goals and context" --to-para 9 --label for
"$NG" link "$F" --from steps --from-para 0 --to donor
"$NG" link "$F" --from steps --from-para 2 --to phone-check
"$NG" link "$F" --from steps --from-para 5 --to metalio

# Tie findings to the user's notes.
"$NG" link "$F" --from metalio --from-para 0 --to "note dump" --to-para 4 --label but
"$NG" link "$F" --from metalio --from-para 1 --to eink-link --label how
"$NG" link "$F" --from eink-link --from-para 4 --to eink-q
"$NG" link "$F" --from eink-q --from-para 0 --to "note dump" --to-para 2 --label "powered by phone"
"$NG" link "$F" --from donor --to "note dump" --to-para 5 --label "board for"
"$NG" link "$F" --from risks --from-para 4 --to "note dump" --to-para 5 --label but
"$NG" link "$F" --from risks --from-para 0 --to donor --to-para 3 --label "second donor"
"$NG" link "$F" --from power --to "note dump" --to-para 3 --label "about"
"$NG" link "$F" --from power --from-para 1 --to phone-check --label "measure with"
"$NG" link "$F" --from lcd --to "goals and context" --to-para 8 --label for
"$NG" tag "$F" "Open questions" donor eink-q

"$NG" group add "$F" --label "Plan" --kind column plan steps
"$NG" group add "$F" --label "E-ink screen" --kind column metalio eink-link eink-q
"$NG" group add "$F" --label "Phone board" --kind column donor risks power phone-check

# The reply.
"$NG" note add "$F" --id reply-1 --title "Reply 1: a plan for the screenless phone" \
  --color 3 --near "goals and context" --open --stdin <<'EOF'
This is doable with a used Pixel 8a, with one big change: the Metalio is a microcontroller e-reader, not Android, so it has to become a dumb display that the phone draws for. The biggest unknowns are running a Pixel with its panel removed and typing the PIN after a reboot with no screen.
The plan, in phases
First steps, starting this week
What the e-ink reader really is
How the phone drives it
Which phone board to use
What breaks when the screen comes off
Battery life, and how to measure your own
The base LCD and buttons
Once the phone is set up, run the phone check (it needs adb on your computer) and send the file back.
Should the e-ink attach by cable or wirelessly?
Colours: purple notes are options to choose from, orange are risks, cyan are researched facts with sources.
Not done: I couldn't open the Metalio firmware repo or confirm how a Pixel behaves with no panel, and the battery figures are estimates until the phone check runs.
EOF
"$NG" link "$F" --from reply-1 --to "goals and context" --label answers
"$NG" link "$F" --from reply-1 --from-para 0 --to "note dump" --to-para 4
"$NG" link "$F" --from reply-1 --from-para 1 --to plan
"$NG" link "$F" --from reply-1 --from-para 2 --to steps
"$NG" link "$F" --from reply-1 --from-para 3 --to metalio
"$NG" link "$F" --from reply-1 --from-para 4 --to eink-link
"$NG" link "$F" --from reply-1 --from-para 5 --to donor
"$NG" link "$F" --from reply-1 --from-para 6 --to risks
"$NG" link "$F" --from reply-1 --from-para 7 --to power
"$NG" link "$F" --from reply-1 --from-para 8 --to lcd
"$NG" link "$F" --from reply-1 --from-para 9 --to phone-check
"$NG" link "$F" --from reply-1 --from-para 10 --to eink-q
"$NG" link "$F" --from reply-1 --from-para 10 --to "Open questions"
