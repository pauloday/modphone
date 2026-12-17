# modphone

Upcycling a used phone into a screenless, pager-like module that drives an e-ink reader, a small LCD and other screens.

## Working on the notes

`main.canvas` is the project's notegraph file (JSON Canvas). The person thinks in it and marks what they want answered; read `docs/AGENT_NOTES.md` for how to read it and how to reply.

One change from that guide: don't hand back a reply script. Write the script (keep it in `replies/reply-N.sh`), run it yourself against `main.canvas` with the notegraph CLI (build it from https://github.com/pauloday/notegraph with `cargo build --release -p notegraph-gui`), then commit the updated canvas here. Use a variable `NG` for the notegraph executable path in any script.

Never edit the canvas JSON by hand; only through the CLI.
