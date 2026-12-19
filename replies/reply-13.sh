#!/usr/bin/env bash
set -euo pipefail
F="${1:?usage: $0 FILE.canvas}"
NG="${NG:-notegraph}"  # notegraph executable; override with NG=/path/to/notegraph

"$NG" note add "$F" --id nobatt --title "Running the Pixel without its battery" --color 5 --stdin <<'EOF'
No one has published a Pixel 9 or 9 Pro running with no battery, so this is untested ground. Here's what is known.
The fuel gauge isn't in the battery: on the Pixel 8 and 9 families it's part of the power chip on the main board. It measures current in and out and runs a model of the cell to estimate charge.
The pack does carry a small memory chip (an EEPROM on an I2C bus) holding its part number, dates and a battery ID. The phone uses that ID to pick the gauge's cell model. One Pixel 8 Pro bring-up found the phone didn't need that chip to boot.
The battery connector's pinout isn't published. Expect power and ground on several pins each, a temperature sensor (thermistor) line, and the EEPROM's two I2C lines. Confirm them with a multimeter on the donor's original pack.
Pixel 8 and newer already have a supported "run from USB" mode: with Charging optimization set to Limit to 80%, the phone stops using the battery once it reaches 80% and runs off the charger. It still needs the battery fitted.
Sources: github.com/derekross/linux-omarchy-mobile PR 175 (Pixel 8 Pro battery EEPROM), github.com/derekross/linux-omamobile PR 294 (Pixel 9a fuel gauge), mobilesyrup.com and howtogeek.com (Pixel bypass charging).
EOF

"$NG" note add "$F" --id batt-q --title "How to power the phone" --color 6 --stdin <<'EOF'
One battery, shared (my pick): a new cell, sized to fit behind the screen, wired to the phone's battery connector through the protection board and memory chip cut from the original pack. The hub and Pi run from the same cell through a 5 V converter. No second battery, no conversion loss for the phone.
Battery eliminator: the module's battery feeds a regulated supply of about 3.9 V into the phone's battery pins, with a resistor in place of the thermistor. Fed from a single cell, this is the shared-battery option plus an extra converter, so it only makes sense if the module's battery is a different voltage.
Original battery plus bypass charging: keep the 9 Pro's own battery and let the hub feed the phone over USB with the 80% limit on, so the phone runs off the hub. Safest and fully supported, but two batteries and the original's size.
EOF

"$NG" note add "$F" --id nobatt-risk --title "Risks: no original battery" --color 2 --stdin <<'EOF'
Current spikes: the modem and processor pull several amps in short bursts. A cell handles that easily; a regulator may sag and reboot the phone mid-call. Use a supply rated well above the peak, with big capacitors at the connector.
Wrong charge reading: the gauge's model is for Google's cell. With a different cell, or a supply, the percentage may be wrong and the phone may shut down early. Maxim-style gauges learn a new cell's capacity over a few cycles, but that's unconfirmed on a Pixel.
Charging: the phone will try to charge whatever is on its battery pins. With an eliminator, block that with the thermistor resistor and a diode, or it will push current back into the supply.
Lithium safety: any bare cell needs the protection board, and the module needs space to let a swollen cell expand.
EOF

"$NG" note add "$F" --id nobatt-test --title "Test on the donor before choosing" --stdin <<'EOF'
- [ ] Before opening anything, set Charging optimization to Limit to 80% and confirm the phone runs off a charger with the battery held at 80%.
- [ ] With the original pack out, map its connector with a multimeter: power, ground, thermistor resistance, and the two I2C lines.
- [ ] Power the phone from a bench supply at 3.9 V, current-limited to about 5 A, through the original pack's board. Check it boots, then make a call and run mobile data to test the spikes.
- [ ] Check the reported battery percentage and health against what you supply.
- [ ] Only then wire a new cell or the eliminator in.
EOF

"$NG" link "$F" --from nobatt --to layout --to-para 3 --label answers
"$NG" link "$F" --from nobatt --from-para 4 --to hub-power --to-para 2 --label "or"
"$NG" link "$F" --from batt-q --to nobatt
"$NG" link "$F" --from batt-q --from-para 0 --to hub --label "powers"
"$NG" link "$F" --from nobatt-risk --to batt-q
"$NG" link "$F" --from nobatt-test --to nobatt-risk --label checks
"$NG" link "$F" --from nobatt-test --to plan --to-para 2 --label "part of"
"$NG" tag "$F" "Open questions" batt-q
"$NG" group add "$F" --label "Phone power" --kind column nobatt batt-q nobatt-risk nobatt-test

"$NG" note add "$F" --id reply-13 --title "Reply 13: no battery is possible, one shared battery is simpler" \
  --color 3 --near reply-12 --open --stdin <<'EOF'
Probably possible, but untested on a Pixel 9: the fuel gauge is on the main board, and the pack only adds a thermistor and a small memory chip, which one Pixel 8 Pro didn't need to boot. Powered from the module's battery, though, an eliminator is just a shared battery with an extra converter. Wiring one new cell straight to the phone's connector is simpler.
What's known about the battery connector and fuel gauge
The three ways to power the phone, and my pick
What could go wrong
What to test on the donor before choosing
Which way do you want to go?
EOF
"$NG" link "$F" --from reply-13 --to reply-12 --label then
"$NG" link "$F" --from reply-13 --from-para 1 --to nobatt
"$NG" link "$F" --from reply-13 --from-para 2 --to batt-q
"$NG" link "$F" --from reply-13 --from-para 3 --to nobatt-risk
"$NG" link "$F" --from reply-13 --from-para 4 --to nobatt-test
"$NG" link "$F" --from reply-13 --from-para 5 --to "Open questions"
