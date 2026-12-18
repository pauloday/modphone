#!/usr/bin/env bash
# Rebuilds main.canvas from scratch around the Pixel 9 Pro.
# Overwrites FILE with an empty canvas first: bash reply-8.sh main.canvas
set -euo pipefail
F="${1:?usage: $0 FILE.canvas}"
NG="${NG:-notegraph}"  # notegraph executable; override with NG=/path/to/notegraph

# Start from an empty canvas on the same grid as before.
printf '%s\n' '{"nodes": [], "edges": [], "notegraph": {"grid": {"width": 640, "height": 852}}}' > "$F"

# --- Paul's notes, carried over word for word ---
"$NG" note add "$F" --id goals --title "goals and context" --stdin <<'EOF'
## Context
I use my phone too much and don't want a new one. However modern life kind of requires an android or iphone (not really but it's way easier to have access).
Most phones available are too big and aimed at use cases I don't want to participate in very often.
E-waste and overproduction/consumption is destroying my habitat and I want to avoid participating in it. We already have too many phones, I want to reuse/repair/upcycle existing ones.
## Goals
- Recycle existing phone hardware into a module akin to a pager, with a simple alphanumeric lcd.
- This module can have screens attached to it (initially a Metalio EINK4 Plus) to fulfill different use cases
- A e-reader screen for regular use (looking up stuff online, maps, text/calls), 
- base lcd for basic calls/texting/camera
- a full color screen for a regular phone stuff
EOF
"$NG" note add "$F" --id dump --title "note dump" --stdin <<'EOF'
want to investigate using a screenless (or simple lcd) modded flagship-ish phone in a small case.
Screen will be a tiny ereader or custom screen device.
Phone has battery for screen device. Initially will just use a 3rd party device (Metalio EINK4 Plus).
Focus is on phone part having relatively huge battery life and basic function (call, text, maybe navigation/camera) with a basic alphanumeric lcd. Displays are the biggest power draw for phones usually so battery doesn't actaully have to be that huge.
ereader/screen gives full android experience, with eink optimized interface. Effectively an external monitor for the phone. Probably some kind of custom launcher per screen (lcd will probably be displaying widgets only).
phone will use a board from an existing phone. want graphene (ideal) or lineage support. hopefully with screen removed can make it a lot smaller, closer to the footprint of the metalio eink4 plus.
EOF
"$NG" note add "$F" --id at --title "where I'm at" \
  --para "I have the metalio device and a working backup phone. I want to start with a screen broken device and go from there. Ideally the software for using the metalio as a display can be developed with my backup phone."
"$NG" note add "$F" --id attach --title "screen attachment" --stdin <<'EOF'
Wireless and via USB-C. Pogo pins are interesting but unless the metalio supports them let's shelf the idea in favor of usb plug.
The screenless module should attach to the screen and make one unified module. For prototyping this will probably just be a rubber band.
EOF
"$NG" note add "$F" --id io --title "I/O" --stdin <<'EOF'
## Pager
The pager should have a basic keypad or maybe qwerty board. This doesn't have to be usable with the screen but if possible it'd be interesting.
EOF
"$NG" note add "$F" --id antenna --title "antenna" \
  --para "I think for the metal segments of the frame which make up the antenna I'm fine with risking making a new one or chopping the frame up and repurposing it."
"$NG" log add "$F" --id git-push --title "git push" --input ./save-push.sh --executable --defaults-stdin <<'EOF'
#!/bin/bash
git add main.canvas
git commit main.canvas -m 'commit from notegraph'
git push
EOF
"$NG" link "$F" --from dump --to goals
"$NG" group add "$F" --label "Paul's notes" --kind column goals dump at attach io antenna git-push

# --- The phone ---
"$NG" note add "$F" --id p9 --title "Donor: Pixel 9 Pro" --color 5 --stdin <<'EOF'
GrapheneOS supports it until at least August 2031, and RCS works there through sandboxed Google Play.
The main board is a rectangle at the top of the phone with the cameras. The USB-C port and SIM tray sit on a separate daughterboard at the bottom, joined by a ribbon cable. Earlier Pixels had a long board wrapped round the battery.
Whole phone: 152.8 × 72 × 8.5 mm, 4700 mAh battery, Tensor G4. USB-C display output works on Pixel 8 and newer, so the colour screen goal needs no custom work.
Buy an unlocked model, not a Verizon one: Verizon Pixels can't unlock the bootloader, so they can't run GrapheneOS.
A cracked screen is fine and fits the upcycle goal, but installing GrapheneOS needs OEM unlocking switched on in Settings, so the touchscreen must still work. Failing that, a USB-C monitor plus a mouse should get you through setup; I haven't confirmed that.
Sources: grapheneos.org FAQ, 9to5google.com and wccftech.com (Pixel 9 Pro teardowns).
EOF

"$NG" note add "$F" --id layout --title "Module layout" --stdin <<'EOF'
Keep the main board where it is, take the screen off, and move the USB-C daughterboard up beside or under the board on a longer ribbon. The battery is then the only thing setting the length.
Without a large display to power, a smaller cell may still last days. Pick its size from the battery baseline rather than guessing.
A rough shape to aim for: the board's width (about 72 mm), the board plus a small battery for length, and the thickness of board, battery and a back cover. Measure the bare board on the donor before drawing anything.
Unknown 1: whether the phone accepts a different battery cell through its own battery connector and fuel gauge. Test it early, since the size plan depends on it.
Unknown 2: the ribbon to the USB-C board carries fast USB and display signals. A home-made extension may only manage slow USB, which is fine for charging and the keyboard but not for a wired colour screen.
EOF

"$NG" note add "$F" --id risks --title "Risks: removing the screen" --color 2 --stdin <<'EOF'
Booting with no panel: I couldn't confirm that a Pixel boots and runs normally with the screen unplugged. Test it before cutting anything.
Unlocking after a reboot: GrapheneOS needs the PIN before anything decrypts. A wired keyboard should let you type it blind; Bluetooth may not be running before the first unlock.
The fingerprint sensor sits under the display, so fingerprint unlock goes with the screen.
Antennas are segments of the metal frame. Making new ones is fine, but check signal strength before and after so you know what it cost.
Heat: on the 9 Pro the display side of the mid-plate helps spread heat. The case has to take that over.
EOF

"$NG" note add "$F" --id power --title "Battery life" --stdin <<'EOF'
With the display off, a phone mostly pays for the modem, Wi-Fi and Bluetooth scanning, and background apps.
Rough guess, not measured: a Pixel idles at about 1% an hour with the screen off, so 3 to 5 days of standby on the full battery. The phone check gives the real number.
Biggest levers: few background apps, LTE only, Wi-Fi off when away, and the e-ink link idle when not in use.
Powering the reader from the phone moves power around but doesn't add any. Feed it only while it's in use.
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

"$NG" link "$F" --from p9 --from-para 1 --to layout --label "makes possible"
"$NG" link "$F" --from p9 --to dump --to-para 5 --label "board for"
"$NG" link "$F" --from p9 --from-para 4 --to at --label "broken donor"
"$NG" link "$F" --from p9 --from-para 2 --to goals --to-para 9 --label "colour screen"
"$NG" link "$F" --from layout --from-para 1 --to power
"$NG" link "$F" --from layout --from-para 4 --to goals --to-para 9 --label "but"
"$NG" link "$F" --from risks --from-para 3 --to antenna
"$NG" link "$F" --from risks --to layout
"$NG" link "$F" --from power --to dump --to-para 3 --label about
"$NG" link "$F" --from power --from-para 1 --to phone-check --label "measure with"
"$NG" group add "$F" --label "Phone module" --kind column p9 layout risks power phone-check

# --- The e-ink screen ---
"$NG" note add "$F" --id metalio --title "Metalio EINK4 Plus" --color 5 --stdin <<'EOF'
Not an Android device: it runs an ESP32-S31 microcontroller, so it can't run apps or a launcher itself. It becomes a plain display that the phone draws for.
In its favour: open MIT-licensed firmware (CloudZao/Metalio-E-INK4-Plus on GitHub, ESP-IDF, the open EPDiy panel driver), capacitive touch, high-speed USB that already carries data (it shows up as a USB disk), Wi-Fi and Bluetooth.
Panel 4.7" 1216 × 684 with frontlight, 2000 mAh, 122 × 71 × 7.8 mm.
No DisplayPort or HDMI input, so the phone's display output can't drive it directly.
Sources: circuitdigest.com (Metalio E-Ink4 Plus on ESP32-S31), comparisontabl.es, blog.the-ebook-reader.com.
EOF

"$NG" note add "$F" --id eink --title "How the phone drives the e-ink" --stdin <<'EOF'
The phone creates a virtual display at the panel's size, runs an e-ink launcher on it, and sends each changed region to the reader. A full black-and-white frame is about 100 KB.
Letting other apps open on that display needs shell-level permission, which Shizuku gives without root. The SideScreen app and scrcpy's --new-display already work this way.
New reader firmware receives the regions, picks the refresh mode (fast partial or full clear), and sends touches back for the phone to inject.
USB-C first: fastest, and it can carry power. Wi-Fi second, using the same frame format. Bluetooth LE is too slow for whole frames.
It all runs on the Xperia 5 III too, so it can be built before the Pixel arrives.
EOF
"$NG" link "$F" --from metalio --from-para 0 --to dump --to-para 4 --label but
"$NG" link "$F" --from metalio --from-para 0 --to eink --label how
"$NG" link "$F" --from eink --from-para 3 --to attach --label "as you asked"
"$NG" link "$F" --from eink --from-para 4 --to at --label "backup phone"
"$NG" group add "$F" --label "E-ink screen" --kind column metalio eink

# --- Keyboard and base screen ---
"$NG" note add "$F" --id keys --title "Keyboard and base screen" --stdin <<'EOF'
QWERTY: BlackBerry Q20 keyboard boards with an RP2040 and an optical trackpad show up as a USB keyboard and mouse with no app (Solder Party BB Q20; similar boards on Tindie; KeebDeck Basic is its successor). The trackpad makes it work with the e-ink too.
Number pad: a 3×4 keypad is smaller and enough for PINs, dialling and T9.
Base screen: a Sharp Memory LCD (for example 2.7" 400×240) is readable in sun and holds an image on microwatts, and it can show widgets.
One small board (an RP2040, say) can drive the LCD and read the keys, appearing to the phone as one USB device.
The phone has one USB-C port, so that board also needs a hub chip for the e-ink port and charging. Marcin Plaza's Z Flip phone hit the same problem: getting power out of the port took resistor tuning.
Sources: pimoroni.com and tindie.com (BB Q20), github.com/solderparty/i2c_puppet, blog.andreszenteno.com (Plaza build write-up).
EOF
"$NG" link "$F" --from keys --to io --label answers
"$NG" link "$F" --from keys --from-para 0 --to risks --to-para 1 --label "types the PIN"
"$NG" link "$F" --from keys --from-para 2 --to goals --to-para 8 --label for

# --- Plan and first steps ---
"$NG" note add "$F" --id plan --title "Plan: phases" --stdin <<'EOF'
Phase 0, on the Xperia: Metalio firmware that shows frames from USB, and the phone app that streams a virtual display to it.
Phase 1, donor: a cracked Pixel 9 Pro on GrapheneOS. Battery baseline, and the blind PIN test with a USB keyboard.
Phase 2, screen off: test booting with the panel unplugged, then take it off and measure the bare board and daughterboard.
Phase 3, layout: the daughterboard on a longer ribbon, and a smaller battery cell, each tested alone.
Phase 4, keyboard and base screen on one small board, over USB.
Phase 5, enclosure and antennas: a printed case joining the module and the e-ink, then signal checks.
Phase 6, colour screen: any USB-C portable monitor through the phone's display output.
EOF
"$NG" note add "$F" --id steps --title "First steps" --stdin <<'EOF'
- [ ] Build and flash the Metalio's stock firmware from source, to prove the toolchain.
- [ ] On the Xperia, install Shizuku and SideScreen and check apps open on a virtual display.
- [ ] On a computer, try scrcpy --new-display=684x1216/300 with a minimal launcher, at the reader's exact size.
- [ ] Buy an unlocked Pixel 9 Pro with a cracked screen whose touch still works.
- [ ] Install GrapheneOS, use it a day with the screen mostly off, then run the phone check.
- [ ] Reboot it and type the PIN on a USB keyboard without touching the screen.
EOF
"$NG" link "$F" --from plan --from-para 0 --to eink
"$NG" link "$F" --from plan --from-para 1 --to p9
"$NG" link "$F" --from plan --from-para 2 --to risks --to-para 0
"$NG" link "$F" --from plan --from-para 3 --to layout
"$NG" link "$F" --from plan --from-para 4 --to keys
"$NG" link "$F" --from plan --from-para 0 --to steps --label "starts with"
"$NG" link "$F" --from steps --from-para 0 --to metalio
"$NG" link "$F" --from steps --from-para 4 --to phone-check
"$NG" group add "$F" --label "Plan" --kind column plan steps

# --- Questions ---
"$NG" note add "$F" --id q-batt --title "How many days per charge?" --color 6 --stdin <<'EOF'
2 days: the smallest cell, and the shortest module.
4 to 5 days: about the phone's own battery.
A week or more: needs the full battery plus strict power settings, so no size saving.
EOF
"$NG" note add "$F" --id q-keys --title "QWERTY or number pad?" --color 6 --stdin <<'EOF'
QWERTY with trackpad: full typing, and works with the e-ink. Bigger, and adds about the keyboard's depth to the module.
Number pad: smallest, covers PINs, calls and T9 texting.
EOF
"$NG" link "$F" --from q-batt --to layout --to-para 1
"$NG" link "$F" --from q-keys --to keys
"$NG" tag "$F" "Open questions" q-batt q-keys

# --- Reply ---
"$NG" note add "$F" --id reply-8 --title "Reply 8: rebuilt around the Pixel 9 Pro" \
  --color 3 --open --stdin <<'EOF'
The canvas is rebuilt around the Pixel 9 Pro. Its separate USB-C daughterboard means the battery is the only thing setting the module's length, so getting under phone size is possible again while keeping GrapheneOS and RCS.
Why the 9 Pro, and what to buy
How the module goes together, and the two unknowns
What could go wrong when the screen comes off
The plan, in phases
First steps: the e-ink side can start now on the Xperia
How many days per charge do you want? That sets the battery and the length.
QWERTY or number pad?
Your own notes are carried over word for word. I left out the ones that are settled now (board pick, folds, stock OS); they're in the repo history. The note dump's border style didn't carry over.
Colours: cyan is researched facts with sources, orange risks, purple options.
EOF
"$NG" link "$F" --from reply-8 --to goals --label answers
"$NG" link "$F" --from reply-8 --from-para 1 --to p9
"$NG" link "$F" --from reply-8 --from-para 2 --to layout
"$NG" link "$F" --from reply-8 --from-para 3 --to risks
"$NG" link "$F" --from reply-8 --from-para 4 --to plan
"$NG" link "$F" --from reply-8 --from-para 5 --to steps
"$NG" link "$F" --from reply-8 --from-para 6 --to q-batt
"$NG" link "$F" --from reply-8 --from-para 7 --to q-keys
"$NG" link "$F" --from reply-8 --from-para 6 --to "Open questions"
