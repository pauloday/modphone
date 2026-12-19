#!/usr/bin/env bash
# Rebuilds main.canvas: Pixel 9 Pro pager with a HyperPixel 4.0 screen; Metalio on hold.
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
The HyperPixel is a backlit LCD with a small computer behind it, so the screen now matters as much as the modem. Keep it off unless you are looking at it.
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
"$NG" note add "$F" --id hp --title "Pager screen: HyperPixel 4.0" --color 5 --stdin <<'EOF'
4.0" IPS LCD, 800 × 480, 60 fps, with a capacitive touch version. Board 58.5 × 97 × 12 mm including its header; active area 86.4 × 51.8 mm. Fits the module's 72 mm width upright.
It's a Raspberry Pi screen: it plugs into the Pi's 40-pin header and uses nearly every pin for a fast parallel (DPI) link. A phone can't drive it directly, so a Pi has to sit behind it.
It's a backlit LCD, not e-ink: sharp and fast, but it draws power whenever the backlight is on. Pimoroni notes the backlight stays lit after the Pi shuts down.
Source: shop.pimoroni.com (HyperPixel 4.0).
EOF

"$NG" note add "$F" --id drive --title "How the phone drives it" --stdin <<'EOF'
A Raspberry Pi Zero 2 W (65 × 30 mm) behind the screen runs scrcpy, which shows an Android display on the HyperPixel and sends touches back. No custom phone app needed to start.
scrcpy's --new-display option makes a separate Android display at the screen's size (for example 480x800), with its own launcher, so the pager has its own home screen.
A keyboard plugged into the Pi is passed through to Android by scrcpy, so the BlackBerry keyboard works too.
Link: Wi-Fi first, because it works today. A USB link later, with the phone as host powering the Pi and the Pi acting as a USB network adapter, should work but I haven't confirmed it.
The cost: USB debugging has to stay on and trusted for scrcpy. On GrapheneOS that's a real security trade-off, worth revisiting once a purpose-built link replaces scrcpy.
EOF

"$NG" note add "$F" --id keys --title "Keyboard" --stdin <<'EOF'
QWERTY first, as you asked: BlackBerry Q10/Q20 keyboard boards with an RP2040 and an optical trackpad show up as a USB keyboard and mouse with no setup (Solder Party BB Q20, open firmware i2c_puppet; ZitaoTech sells a similar one on Tindie; KeebDeck Basic is the BB Q20's successor).
The BlackBerry Q10 phone was about 67 mm wide, so its keyboard fits the 72 mm module. I couldn't find the bare keyboard's height; measure it, since it adds to the length.
Plug it into the Pi for everyday use. For typing the PIN after a reboot, it may need to go straight into the phone, since scrcpy depends on the phone's debugging link being up.
Fallback for space: a 3×4 number pad.
Sources: pimoroni.com and tindie.com (BB Q20), github.com/solderparty/i2c_puppet.
EOF

"$NG" note add "$F" --id stack --title "Fitting it together" --stdin <<'EOF'
Face: the HyperPixel (97 mm tall) with the keyboard under it, BlackBerry style. My rough guess is about 130 mm long by 72 mm wide; measure the keyboard to firm that up.
Behind the screen: the Pi Zero 2 W, the phone board and the battery. The HyperPixel's 12 mm already includes its header, so a Pi on short pins adds only a few mm.
With the screen now the longest part, the phone's battery length matters less: a battery up to the screen's length costs no extra size.
EOF

"$NG" note add "$F" --id hp-risk --title "Risks: HyperPixel setup" --color 2 --stdin <<'EOF'
Power: a lit LCD plus a Pi Zero 2 W probably draws around 1 to 2 W, several times a phone's standby. My guess, not measured. Blank the screen and idle the Pi when the pager is down.
Two batteries or one: the Pi can run off the phone over USB, or off the module's battery directly. Running it from the phone's battery needs the phone to supply power through its port.
Unlock after reboot: unconfirmed whether scrcpy can reach the phone before the first unlock. Keep a way to plug the keyboard straight into the phone.
scrcpy decoding 800 × 480 video on a Pi Zero 2 W should be fine, but test the lag before building around it.
EOF

"$NG" note add "$F" --id metalio --title "On hold: Metalio" --stdin <<'EOF'
Set aside for now. Key facts so they aren't lost: it's an ESP32-S31 microcontroller e-reader, not Android, with open MIT firmware (CloudZao/Metalio-E-INK4-Plus), touch, and high-speed USB.
Plan when it comes back: the phone draws a virtual display and streams changed regions to it over USB, then Wi-Fi.
The full notes are in the repo history.
EOF

"$NG" link "$F" --from hp --to goals --to-para 8 --label for
"$NG" link "$F" --from hp --from-para 1 --to drive --label "so"
"$NG" link "$F" --from drive --from-para 2 --to keys
"$NG" link "$F" --from drive --from-para 3 --to attach --label "as you asked"
"$NG" link "$F" --from keys --to io --label answers
"$NG" link "$F" --from keys --from-para 2 --to risks --to-para 1 --label "types the PIN"
"$NG" link "$F" --from stack --from-para 0 --to keys --to-para 1 --label needs
"$NG" link "$F" --from stack --from-para 2 --to layout --label "relaxes"
"$NG" link "$F" --from hp-risk --from-para 0 --to power
"$NG" link "$F" --from hp-risk --from-para 2 --to keys --to-para 2
"$NG" link "$F" --from hp-risk --to drive
"$NG" link "$F" --from metalio --to attach --label "on hold"
"$NG" group add "$F" --label "Pager screen and keyboard" --kind column hp drive keys stack hp-risk

# --- Plan and first steps ---
"$NG" note add "$F" --id plan --title "Plan: phases" --stdin <<'EOF'
Phase 0, on the Xperia: HyperPixel on a Pi Zero 2 W running scrcpy over Wi-Fi, with the keyboard on the Pi. A working pager screen before any phone surgery.
Phase 1, donor: a cracked Pixel 9 Pro on GrapheneOS. Battery baseline, and the blind PIN test with a USB keyboard.
Phase 2, screen off: test booting with the panel unplugged, then take it off and measure the bare board and daughterboard.
Phase 3, layout: the daughterboard on a longer ribbon, a battery sized to the screen, and the Pi on the phone's USB.
Phase 4, enclosure and antennas: a printed case around screen, keyboard, Pi, board and battery, then signal checks.
Phase 5, other screens: a USB-C colour monitor through the display output; the Metalio when it comes back.
EOF
"$NG" note add "$F" --id steps --title "First steps" --stdin <<'EOF'
- [ ] Order the HyperPixel 4.0 (touch), a Raspberry Pi Zero 2 W with headers, and a BB Q20-style keyboard.
- [ ] Set up Raspberry Pi OS with the HyperPixel overlay, then install scrcpy on the Pi.
- [ ] Turn on wireless debugging on the Xperia and run scrcpy --new-display=480x800 from the Pi.
- [ ] Plug the keyboard into the Pi and check it types on the phone.
- [ ] Buy an unlocked Pixel 9 Pro with a cracked screen whose touch still works.
- [ ] Install GrapheneOS, use it a day with the screen mostly off, then run the phone check.
EOF
"$NG" link "$F" --from plan --from-para 0 --to drive
"$NG" link "$F" --from plan --from-para 1 --to p9
"$NG" link "$F" --from plan --from-para 2 --to risks --to-para 0
"$NG" link "$F" --from plan --from-para 3 --to layout
"$NG" link "$F" --from plan --from-para 5 --to metalio
"$NG" link "$F" --from plan --from-para 0 --to steps --label "starts with"
"$NG" link "$F" --from steps --from-para 0 --to hp
"$NG" link "$F" --from steps --from-para 5 --to phone-check
"$NG" group add "$F" --label "Plan" --kind column plan steps

# --- Questions ---
"$NG" note add "$F" --id q-batt --title "How many days per charge?" --color 6 --stdin <<'EOF'
A day of real use: a battery about the screen's length is plenty, and costs no extra size.
Several days: needs the screen and Pi to sleep hard between uses. Measure the Pi setup's draw before choosing.
EOF
"$NG" link "$F" --from q-batt --to stack --to-para 2
"$NG" tag "$F" "Open questions" q-batt

# --- Reply ---
"$NG" note add "$F" --id reply-10 --title "Reply 10: HyperPixel 4.0 as the pager screen" \
  --color 3 --open --stdin <<'EOF'
The HyperPixel makes the first version much simpler: put a Raspberry Pi Zero 2 W behind it running scrcpy, and you get a real Android screen with touch and keyboard, with no custom phone software. The trade-off is power: it's a lit LCD plus a small computer.
The screen
How the phone drives it
The keyboard
How it fits together
What could go wrong
The plan and first steps now start with the HyperPixel on the Xperia.
How many days per charge do you want? With this screen it decides the battery.
The e-ink research and the Metalio notes are in the repo history; the Metalio keeps a short on-hold note. Your notes are carried over word for word.
Colours: cyan is researched facts with sources, orange risks, purple options.
EOF
"$NG" link "$F" --from reply-10 --to goals --label answers
"$NG" link "$F" --from reply-10 --from-para 1 --to hp
"$NG" link "$F" --from reply-10 --from-para 2 --to drive
"$NG" link "$F" --from reply-10 --from-para 3 --to keys
"$NG" link "$F" --from reply-10 --from-para 4 --to stack
"$NG" link "$F" --from reply-10 --from-para 5 --to hp-risk
"$NG" link "$F" --from reply-10 --from-para 6 --to plan
"$NG" link "$F" --from reply-10 --from-para 7 --to q-batt
"$NG" link "$F" --from reply-10 --from-para 8 --to metalio
