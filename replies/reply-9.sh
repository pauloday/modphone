#!/usr/bin/env bash
# Rebuilds main.canvas: Pixel 9 Pro pager with its own small e-ink screen; Metalio on hold.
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
Whole phone: 152.8 × 72 × 8.5 mm, 4700 mAh battery, Tensor G4. USB-C display output works on Pixel 8 and newer, so a full colour monitor needs no custom work later.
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
Biggest levers: few background apps, LTE only, Wi-Fi off when away.
An e-ink pager screen draws power only while it changes, so it barely shows up in the total. Redraw on events, not on a timer.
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

# --- Pager screen ---
"$NG" note add "$F" --id screens --title "Pager screen options" --color 5 --stdin <<'EOF'
| screen | size (mm) | pixels | colours | refresh |
|---|---|---|---|---|
| Waveshare 3.6" e-Paper (E), E Ink Spectra 6 | 86.6 × 56 | 600 × 400 | 6 | 15 s full, no partial |
| Waveshare 3.7" e-Paper (G) | 93 × 53 | 416 × 240 | black, white, red, yellow | 12–20 s, no partial |
| Waveshare 3.7" e-Paper, mono | 93.3 × 54.9 | 480 × 280 | black, white, 4 greys | 3 s full, 0.3 s partial |
| JDI LPM027M128B colour memory LCD (not e-ink) | 61.8 × 40.1 | 400 × 240 | 8 | fast, several times a second |
Small colour e-ink today means E Ink Spectra 6 or red/yellow panels: good colour, but every change is a 15 to 20 second full flash. Fine for a widget page that updates every few minutes; too slow for typing a text or scrolling a list. Kaleido 3, the faster colour e-ink in e-readers, starts at 6 inches.
Mono e-ink with partial refresh redraws a line of text in about 0.3 s, so it suits a pager you type on.
The colour memory LCD isn't e-ink but looks and behaves like it: reflective, readable in sun, microwatts to hold an image, and fast enough to type on. It's the smallest option and the only one that is both colour and quick. The same kind of screen is in Garmin watches.
All of these talk SPI, so a small microcontroller drives them and the phone sends it what to draw.
Sources: waveshare.com (3.6" e-Paper HAT+ (E), 3.7" e-Paper HAT+ (G), 3.7" e-Paper, 4" e-Paper (E)), lcds-screen.com (JDI LPM027M128B), eink.com (Kaleido 3 sizes).
EOF

"$NG" note add "$F" --id keys --title "Keyboard" --stdin <<'EOF'
QWERTY first, as you asked: BlackBerry Q10/Q20 keyboard boards with an RP2040 and an optical trackpad show up as a USB keyboard and mouse with no app (Solder Party BB Q20, open firmware i2c_puppet; ZitaoTech sells a similar one on Tindie; KeebDeck Basic is the BB Q20's successor).
The BlackBerry Q10 phone was about 67 mm wide, so its keyboard fits the module's 72 mm. I couldn't find the bare keyboard's height; measure it, since it sets the length.
Fallback for space: a 3×4 number pad, enough for PINs, dialling and T9.
A wired keyboard also lets you type the PIN after a reboot with no screen.
Sources: pimoroni.com and tindie.com (BB Q20), github.com/solderparty/i2c_puppet.
EOF

"$NG" note add "$F" --id face --title "Screen and keyboard on one face" --stdin <<'EOF'
At 72 mm wide, every screen above fits upright, with the keyboard under it, BlackBerry style.
Rough face lengths, guessing about 30 mm for the keyboard plus edges: colour memory LCD about 80 mm, 3.6" or 3.7" e-ink about 125 mm. These are guesses until the keyboard is measured.
So the screen, not the battery, may set the module's length. The 2.7" colour memory LCD is the one that keeps it pager-sized; the 3.6" panels land near phone length.
One small board (an RP2040, say) drives the screen and reads the keys, and shows up to the phone as one USB device. The phone has one USB-C port, so that board also needs to pass charging through. Marcin Plaza's Z Flip phone hit the same problem: getting power out of the port took resistor tuning.
EOF

"$NG" note add "$F" --id q-screen --title "Colour, or fast enough to type on?" --color 6 --stdin <<'EOF'
Colour memory LCD, 2.7" (my pick): colour and fast, smallest module. Not technically e-ink, and lower resolution.
Colour e-ink, 3.6" Spectra 6: real e-ink colour, but 15 s per change, so mostly a widget page. Near phone length with a keyboard.
Mono e-ink, 3.7": fast partial refresh and sharp text, no colour. Also near phone length.
EOF

"$NG" note add "$F" --id metalio --title "On hold: Metalio" --stdin <<'EOF'
Set aside for now. Key facts so they aren't lost: it's an ESP32-S31 microcontroller e-reader, not Android, with open MIT firmware (CloudZao/Metalio-E-INK4-Plus), touch, and high-speed USB.
Plan when it comes back: the phone draws a virtual display through Shizuku and streams changed regions to it over USB, then Wi-Fi.
The full notes are in the repo history.
EOF

"$NG" link "$F" --from screens --to goals --to-para 8 --label for
"$NG" link "$F" --from screens --from-para 6 --to q-screen
"$NG" link "$F" --from keys --to io --label answers
"$NG" link "$F" --from keys --from-para 3 --to risks --to-para 1 --label "types the PIN"
"$NG" link "$F" --from face --from-para 1 --to keys --to-para 1 --label "needs"
"$NG" link "$F" --from face --from-para 2 --to layout --label "competes with"
"$NG" link "$F" --from face --from-para 2 --to screens --to-para 5
"$NG" link "$F" --from q-screen --to face
"$NG" link "$F" --from metalio --to attach --label "on hold"
"$NG" group add "$F" --label "Pager screen and keyboard" --kind column screens face keys q-screen

# --- Plan and first steps ---
"$NG" note add "$F" --id plan --title "Plan: phases" --stdin <<'EOF'
Phase 0, on the Xperia: a dev board driving the chosen screen and keyboard over USB, and a phone app that sends it the time, notifications, calls and texts.
Phase 1, donor: a cracked Pixel 9 Pro on GrapheneOS. Battery baseline, and the blind PIN test with a USB keyboard.
Phase 2, screen off: test booting with the panel unplugged, then take it off and measure the bare board and daughterboard.
Phase 3, layout: the daughterboard on a longer ribbon, and a smaller battery cell, each tested alone.
Phase 4, one board for screen and keyboard, sized to the module.
Phase 5, enclosure and antennas: a printed case, then signal checks.
Phase 6, other screens: a USB-C colour monitor through the display output; the Metalio when it comes back.
EOF
"$NG" note add "$F" --id steps --title "First steps" --stdin <<'EOF'
- [ ] Pick the pager screen and order it with a driver board.
- [ ] Order a BB Q20-style keyboard and measure it.
- [ ] Wire both to an RP2040 dev board, and check the Xperia sees the keyboard and can send the board something to draw.
- [ ] Buy an unlocked Pixel 9 Pro with a cracked screen whose touch still works.
- [ ] Install GrapheneOS, use it a day with the screen mostly off, then run the phone check.
- [ ] Reboot it and type the PIN on a USB keyboard without touching the screen.
EOF
"$NG" link "$F" --from plan --from-para 0 --to face
"$NG" link "$F" --from plan --from-para 1 --to p9
"$NG" link "$F" --from plan --from-para 2 --to risks --to-para 0
"$NG" link "$F" --from plan --from-para 3 --to layout
"$NG" link "$F" --from plan --from-para 6 --to metalio
"$NG" link "$F" --from plan --from-para 0 --to steps --label "starts with"
"$NG" link "$F" --from steps --from-para 0 --to q-screen
"$NG" link "$F" --from steps --from-para 4 --to phone-check
"$NG" group add "$F" --label "Plan" --kind column plan steps

# --- Questions ---
"$NG" note add "$F" --id q-batt --title "How many days per charge?" --color 6 --stdin <<'EOF'
2 days: the smallest cell, and the shortest module.
4 to 5 days: about the phone's own battery.
A week or more: needs the full battery plus strict power settings, so no size saving.
EOF
"$NG" link "$F" --from q-batt --to layout --to-para 1
"$NG" tag "$F" "Open questions" q-screen q-batt

# --- Reply ---
"$NG" note add "$F" --id reply-9 --title "Reply 9: small e-ink pager screen, Metalio on hold" \
  --color 3 --open --stdin <<'EOF'
Small colour e-ink exists, but only in slow kinds: every change takes 15 to 20 seconds. That's fine for a widget page but too slow for typing. If colour and speed both matter, a 2.7" colour memory LCD (reflective, e-ink-like, but not e-ink) is the closest fit, and it keeps the module smallest.
The screens compared
How screen and keyboard fit on a 72 mm face, and why the screen may set the length
QWERTY, with a number pad as the fallback
Colour, or fast enough to type on?
How many days per charge do you want?
The plan and first steps now start with the pager screen and keyboard on the Xperia.
The Metalio is on hold, with a short note so the key facts aren't lost. Your notes are carried over word for word.
Colours: cyan is researched facts with sources, orange risks, purple options.
EOF
"$NG" link "$F" --from reply-9 --to goals --label answers
"$NG" link "$F" --from reply-9 --from-para 1 --to screens
"$NG" link "$F" --from reply-9 --from-para 2 --to face
"$NG" link "$F" --from reply-9 --from-para 3 --to keys
"$NG" link "$F" --from reply-9 --from-para 4 --to q-screen
"$NG" link "$F" --from reply-9 --from-para 5 --to q-batt
"$NG" link "$F" --from reply-9 --from-para 6 --to plan
"$NG" link "$F" --from reply-9 --from-para 7 --to metalio
"$NG" link "$F" --from reply-9 --from-para 4 --to "Open questions"
