#!/usr/bin/env bash
set -euo pipefail
F="${1:?usage: $0 FILE.canvas}"
NG="${NG:-notegraph}"  # notegraph executable; override with NG=/path/to/notegraph

"$NG" note add "$F" --id hub-power --title "Powering the phone through the hub" --stdin <<'EOF'
Yes. USB-C keeps power and data roles separate, so the phone can be the USB host for the hub's devices while the hub charges it. USB-C docks with charge passthrough do exactly this, and Pixels generally work with them.
So the module's battery feeds a charger chip on the hub, which powers the Pi, screen, keyboard, SD reader and headphone DAC, and charges the phone over the same port.
It doesn't remove the phone's own battery: phones generally won't run on USB power alone, so a cell stays on the phone's battery connector.
That cell can be the original 9 Pro battery if it fits behind the 97 mm screen, which would skip the battery-swap question entirely. Measure it on the donor.
Costs: two batteries, and some energy lost converting from one to the other, maybe 10 to 20%. That's my estimate, not measured. Turning on the phone's charge limit (80%) keeps the always-topped-up battery from wearing out early.
EOF
"$NG" link "$F" --from hub-power --from-para 0 --to hp-risk --to-para 1 --label answers
"$NG" link "$F" --from hub-power --from-para 3 --to layout --to-para 3 --label "may skip"
"$NG" link "$F" --from hub-power --from-para 1 --to hub

"$NG" note add "$F" --id reply-12 --title "Reply 12: yes, the hub can power the phone" \
  --color 3 --near reply-11 --open --stdin <<'EOF'
Yes: a hub with charge passthrough lets the module's battery charge the phone while the phone runs the hub's devices. The phone still needs a cell on its own connector, but if the original battery fits behind the screen, no battery swap is needed.
How it works, and what it costs
EOF
"$NG" link "$F" --from reply-12 --to reply-11 --label then
"$NG" link "$F" --from reply-12 --from-para 1 --to hub-power
