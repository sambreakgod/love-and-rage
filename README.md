# Last Nerve

A touch-first relationship comedy puzzle game by BreakGod Studios. This Godot 4.3 beta has 12 campaign levels, 10 personalities, 4 rooms, 36 pranks, 7 hidden combos and 10 secret weaknesses.

## Play

Choose Play → Campaign → First offence. Select a partner, then tap sparkling objects. Try changing the TV channel and dragging the remote to the star cushion. Hold objects for about half a second for alternate pranks. Swipe across empty space or tap the arrows to change rooms. Mouse clicks and drags work too.

Follow the current objective and fill the rage bar before your partner cools down. Use fewer moves for more stars. The pause button offers restart, instructions and menu access. Coins, outfits, medals, personal bests and campaign progress are local to your browser profile and site. Clearing site storage resets them.

## Develop and test

Install the standard Godot 4.3 stable editor and its matching export templates. Import project.godot and press F5. There are no add-ons, credentials or backend services. From the checkout, with the 4.3 binary named godot on PATH, run

```sh
godot --headless --editor --quit
godot --headless --script tests/campaign.gd
mkdir -p build
touch build/.gdignore
godot --headless --export-release Web build/index.html
python3 -m http.server 8123 --directory build
```

Open the HTTP server in a WebGL 2 browser. The Web preset disables threads and needs no cross-origin isolation headers. For phone testing on a trusted LAN, use the server machine's LAN address on port 8123. For a one-file build run `python3 tools/standalone.py` after export. Serve build/Last-Nerve.html over HTTP or HTTPS in a modern browser with DecompressionStream. Device file viewers may block scripts, audio or persistent saves.

## GitHub Pages

Select GitHub Actions under Settings → Pages → Source. Push the project to main or run Publish Last Nerve manually. The workflow verifies the official Godot archives, runs the campaign test, exports the non-threaded build and deploys it to Pages. The deployment job reports the live URL.

See [Sam's guide](docs/FOR_SAM.md) for tuning and scope. Titan One is distributed under the [SIL Open Font License](art/OFL.txt). Godot is [MIT licensed](https://godotengine.org/license/).
