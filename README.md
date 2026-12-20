# Last Nerve

A touch-first relationship comedy puzzle game by BreakGod Studios. This Godot 4.3 beta has nine modes, 28 campaign levels, 10 personalities, 12 locations, 108 pranks, 23 hidden combos and 10 secret weaknesses.

## Play

A fresh profile opens a guided practice round. Follow the hand to learn how to change channels, hide the remote, hold objects, move rooms and dodge a pillow. The lesson waits for each gesture. Tap Skip to go straight to the title, or choose Tutorial there to replay. Practice never grants coins, unlocks levels or replaces a record.

Choose Play → Campaign → First offence. Select a partner, then tap sparkling objects. Try changing the TV channel and dragging the remote to the star cushion. Hold objects for about half a second for alternate pranks. Swipe across empty space or tap the arrows to change rooms. Mouse clicks and drags work too.

Follow the current objective and fill the rage bar before your partner cools down. Use fewer moves for more stars. The pause button offers restart, instructions and menu access. Coins, outfits, medals, personal bests and campaign progress are local to your browser profile and site. Clearing site storage resets them.

## Controls and accessibility

The top bar tracks rage. The yellow line below the scene shows the current objective. A white sparkle marks an unused prop. Green dots mark used props. Repeating a prank gives less rage. Release a drag over its destination or hold the source for half a second in normal play. Use the arrows if swiping is uncomfortable. After 15 seconds without progress, look for a hand or a direction under the objective.

Settings is available on the title screen and in the pause menu. During practice, tap the pause icon to open it directly. Music, sound effects, vibration, reduced motion and reduced effects are saved independently. Vibration starts off and depends on browser and hardware support.

## Outings

Choose Play → Campaign → Outings → Try in Sandbox to visit the supermarket anytime. Tap the shopping list, then drag the cereal box to the trolley. Go right to the restaurant, read the menu and drag the chips to the burger. The Handbook has an Outings page for all four new combos.

Finish level 12 to unlock the first outing in Campaign. On levels 13 and 15, distract your partner before attempting the second step. Use Call aisle 3 at the supermarket or Call waiter at the restaurant. The distraction covers two pranks within five seconds. Each correct step gives you ten seconds to complete the next one.

## Holiday

Choose Play → Campaign and use the top-right chapter button until you see Airport / Holiday resort. Select Try in Sandbox to explore both immediately. Tap the suitcase and drag Keith the garden gnome onto it. Go right to the resort to find him on the beach. Tap the juice and drag the parasol over it.

Campaign levels 17–20 unlock in order after level 16. Gate call distracts your partner at the airport. Ice cream! gives you cover at the resort. In the finale, move from airport to beach within ten seconds of packing Keith.

## Seasons

In Play → Campaign, cycle the top-right chapter button to Seasons. Choose Try in Sandbox to go camping immediately. Tap the tent and drag the muddy boots to it. Go right to Christmas dinner, shake the present and drag a sprout into it.

Complete level 20 to unlock the four timed levels in this chapter. Use Owl call before muddying the tent in level 21 and Door knock before pouring gravy over the pudding in level 23. Watch Gran and Uncle Len when you pull a cracker.

## Finale

Choose Play → Campaign and cycle the top-right chapter button to Finale. Select Try in Sandbox to visit the wedding. Tap the cake and drag Keith onto it. Go right to the flat-pack shop, tap the shelf and drag the screws onto it.

Finish level 24 to unlock the wedding in Campaign. Use Group photo on level 25 and Free samples on level 27 to distract your partner. Level 28 takes five moves for three stars. Finish it to see your total out of 84 stars.

## Sneaking and counterattacks

Watch the lower meter. When it says Quiet left or Quiet right, do a quiet prank on that side to attract less attention. Noisy actions and repeats raise suspicion quickly. Ring the bell to cover your next two pranks within five seconds. The bell recharges in ten seconds. Get caught and you have two seconds to tap DODGE before a flying pillow costs you 15 rage. Getting caught also costs a star, even if you dodge.

Try Final whistle in Campaign. Hold the TV to spoil the score, tap it to change channel, ring the bell and drag the remote to the cushion. Each timed step gives you ten seconds. Sandbox lets you learn the gestures without penalties.

| Challenge | Goal |
| --- | --- |
| Don't Get Caught | Perform five distinct pranks without being spotted. |
| Couples Chaos | Take turns on one device. The faster player to reach 100% wins. |
| Revenge | Dodge five pillows in a row. |
| Date Night Disaster | Follow five timed steps across the house and reach 100% rage. |
| One Last Nerve | Start at 99% and use the dialogue clue to find the final prank in three guesses. |

The results card includes a Copy score button for sharing a text summary where clipboard access is allowed.

## Develop and test

Install the standard Godot 4.3 stable editor and its matching export templates. Import project.godot and press F5. There are no add-ons, credentials or backend services. From the checkout, with the 4.3 binary named godot on PATH, run

```sh
godot --headless --editor --quit
godot --headless --script tests/campaign.gd
godot --headless --script tests/stealth.gd
godot --headless --script tests/tutorial.gd
mkdir -p build
touch build/.gdignore
godot --headless --export-release Web build/index.html
python3 -m http.server 8123 --directory build
```

Open the HTTP server in a WebGL 2 browser. The Web preset disables threads and needs no cross-origin isolation headers. For phone testing on a trusted LAN, use the server machine's LAN address on port 8123. For a one-file build run `python3 tools/standalone.py` after export. Serve build/Last-Nerve.html over HTTP or HTTPS in a modern browser with DecompressionStream. Device file viewers may block scripts, audio or persistent saves.

## GitHub Pages

Select GitHub Actions under Settings → Pages → Source. Push the project to main or run Publish Last Nerve manually. The workflow verifies the official Godot archives, runs the campaign, stealth and tutorial tests, exports the non-threaded build and deploys it to Pages. The deployment job reports the live URL.

See [Sam's guide](docs/FOR_SAM.md) for tuning and scope. Titan One is distributed under the [SIL Open Font License](art/OFL.txt). Godot is [MIT licensed](https://godotengine.org/license/).

## Screenshots

| Title | Drag lesson | Pillow dodge | Settings |
| --- | --- | --- | --- |
| ![Last Nerve title screen](docs/screens/Title.png) | ![Dragging the remote onto the cushion](docs/screens/04-Remote.png) | ![Dodging a pillow in the kitchen](docs/screens/08-Dodge.png) | ![Audio, vibration and motion controls](docs/screens/15-Settings.png) |

| Gamer | Restaurant | Campsite | Wedding |
| --- | --- | --- | --- |
| ![Two Gamer outfits](docs/screens/Gamer.png) | ![Burger and chips](docs/screens/Room-05.png) | ![Camping by the lake](docs/screens/Room-08.png) | ![Wedding reception](docs/screens/Room-10.png) |

## Saturday Morning demo

Saturday Morning is a standalone living-room experiment with no campaign or save dependencies. Run `python3 tools/saturday.py` to create `build/saturday/index.html`. Open that file directly or serve the build directory. The Pages workflow includes it at `/love-and-rage/saturday/` alongside the main game.

Wait for your partner to watch the match or tap the television for a distraction. Pull the remote down, slide the cover off and drag both flat batteries in. Pick a channel, then swipe down or tap Duck. The last half-second earns a gold timing bonus. The top-left arrow restarts the scene.

For the optional mobile smoke test, install the Python Playwright package and Chromium, build the demo and run `python3 tests/saturday.py`. The test exercises the standalone file, both failures and retries, three channels and the late dodge.
