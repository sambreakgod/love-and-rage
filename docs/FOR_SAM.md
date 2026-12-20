# Last Nerve · Sam's guide

## How a round works

The player can choose either partner with any of the ten profiles. Campaign assigns the profile per level. Speed Rage records the fastest finish, Sandbox removes cooling and defences, and Daily Challenge cycles through 120 location and profile pairs using the UTC day at launch. You can leave the starting room in every mode. Sandbox rounds restart from the results screen.

The sparkles mark touch targets. Green dots show objects already used. Hold the TV, crisps, plates, biscuit, alarm, Zzz, duck, shower, cereal, banana, chips or phone for an alternate action. Hide the remote by holding it or dragging it to the cushion. Dunk by holding the biscuit or dragging it into the tea.

| Medal | Consecutive actions |
| --- | --- |
| Match Day Madness | Change channel → hide remote |
| Domestic Disaster | Scatter socks → open cupboard → abandon dishes |
| Tea Travesty | Make weak tea → dunk biscuit |
| Sleep Saboteur | Steal duvet → goose alarm |
| Midnight Disco | Lights on → play bad music |
| Royal Flush | Lift the toilet seat → use the last roll |
| Bubble Trouble | Tap the suds → drag the duck to the suds or hold the duck |
| Trolley Folly | Bin the list → drag cereal to the trolley |
| Double Beep | Tap scanner → drag banana to scanner |
| Chip Heist | Read menu → drag chips to burger |
| Pics Before Puds | Tap camera phone → drag phone to cake |
| Excess Baggage | Repack suitcase → drag gnome to suitcase |
| First Class Nap | Claim window seat → drag neck pillow to seat |
| Dawn Patrol | Move sunbed → drag towel to sunbed |
| VIP Juice | Slurp juice → drag parasol to juice |
| Bog Standard | Zip the tent → drag muddy boots to tent |
| Campfire Coal | Tap the campfire → drag marshmallow to fire |
| Gravy Mistake | Claim the pudding → drag gravy to pudding |
| Secret Sprout | Shake the present → drag sprout to present |
| Best Gnome | Tap the cake → drag Keith to cake |
| Vow Karaoke | Tap the speaker → drag mic to speaker |
| Some Assembly Missing | Tap the sofa → drag manual to sofa |
| Shelf Destruction | Tap the shelf → drag screws to shelf |

Changing rooms preserves combo history. A different prank breaks the sequence. Most campaign objectives allow intervening pranks. Final whistle, Biscuit rescue, Wake-up call, levels 13–28 and Date Night Disaster require the exact sequence with ten seconds between steps. If rage fills too soon it stops at 99 until you finish the steps.

## Onboarding and saves

The 13 self-paced steps in lesson.gd teach the controls with real action IDs and the same combo formula as the campaign. Practice stages suspicion, freezes the return and dodge timers, and requires the drag and hold gestures explicitly. The normal game still accepts a long press instead of a drag. coach.gd draws the gesture cues and score bursts above the room.

The save remains user://nerve.json. On the Web, a synchronous copy in localStorage protects the last write while Godot flushes IndexedDB. On load the more recent copy wins. If localStorage is blocked the game still uses the file. A legacy save without a tutorial flag is treated as a returning player. The old sound flag also seeds the music preference. Skipping or finishing sets tutorial to true. Persisted motion and effects flags mean *reduce* when true. No existing rule IDs have changed.

Campaign levels 1–5 add five down to one extra rage per prank, relax suspicion, disable automatic cooling and tidying, and allow two extra moves for three stars. The original timed chains and cover requirements still apply. Hints begin immediately on those levels. In later levels the game points out unfamiliar drags and holds and gives a specific suggestion after 15 seconds without progress.

## Art and audio

The original AI-generated title illustration and three four-room texture sheets are in art/. Godot imports the artwork with lossy compression. The same quadrants provide level previews. The props, characters, speech and effects use Godot drawing commands. Keep the seven target centres per scene in room.gd aligned with the illustrations. sound.gd synthesises the music loop, pitch-changing voice reactions and short effects locally.

## Tuning

Edit rules.tres with Godot closed or use the Inspector. The rules.gd resource defines the following arrays. IDs start at zero and saved data uses their positions, so append content or migrate saves before reordering.

* Each action holds a label, rage points and a reaction. Nine consecutive IDs belong to each room. The first seven map to visible slots and the last two are hold actions. Increase the second value of Change channel from 16 to 20 to make the TV more powerful.
* Each personality holds a name, clue, list of sensitive action IDs, a pet peeve reaction, a pair of secret action IDs and a special outburst. Sensitive actions add eight points before the repeat penalty. main.gd divides by one plus 1.5 times prior uses and rounds down. Repeated actions stay less effective until restart.
* Each combo pairs a medal name with an ordered action list. The default bonus is 23 rage. Discovery adds ten coins once. The handbook shows seven home combos, four outings, four holiday combos, four seasonal combos and four finale combos on separate pages.
* A level stores title, starting room, personality, ordered objectives and the three-star move limit. Every two moves over par cost one star, beginning with the first extra move. One star is guaranteed on success. Wins award ten coins per star. The first twelve levels are on the Home page, levels 13–16 are under Outings, levels 17–20 are under Holiday, levels 21–24 are under Seasons and levels 25–28 are under Finale.

The five mood ranges end at 20, 40, 60, 80 and 100. After five idle seconds decay starts at 1.4 points per second. In main.gd, tick_round() handles recovery, tidying, the partner’s return and pillow hits. The overlay chooses a finish based on the current personality. The partner scene draws the face, hair, fists and clothes. ink.gd supplies the drawing functions. room.gd owns coordinates and hit testing, and item.gd draws each prop. Keep these in sync when moving a target. Run the campaign test after tuning, then try gestures in the Web build. Tests use an in-memory save.

## Scope and extensions

This beta includes four household rooms, a supermarket, a restaurant, an airport, a holiday resort, a campsite, a family Christmas dinner, a wedding and a flat-pack furniture shop. All beta rooms and personalities are available for free play immediately. The wardrobe spends earned coins only. No ad SDK, paid packs, analytics or payment processing is connected. Keep the campaign independent of optional purchases. A future rewarded hint can reveal the next missing combo step in the handbook. Handle store entitlements separately from the editable local JSON save.

## Personality secrets

Choose Speed Rage or Sandbox to cycle through all ten personalities. Each partner wears a profile accessory drawn in partner.gd. Profiles are available immediately. The campaign uses the profile assigned to each level in rules.tres.

Open Handbook → Secrets to see the first prank of each pair. Complete both pranks in order with the matching personality to earn 20 bonus rage once per round. The first discovery adds ten coins and permanently reveals the second action in that browser. For example, choose Gamer, tap the stereo and hide the remote. Change secret_bonus in rules.gd to adjust the reward. Preserve profile array order because it identifies saved discoveries, personal bests and accessories.

## Stealth and new challenges

lookout.gd tracks attention, distractions, guard timers and pillow throws. Its tick method runs only on the active round clock. Quiet actions add 35 suspicion or 12 on the side opposite the partner during a patrol. Noisy actions add 49. Each repeat adds 18 more up to 36 extra. Attention drops by five points per second. Getting caught cancels the attempt, breaks the combo and costs one star down to a minimum of one. Dodge to keep the current timed objective. A hit resets the timed chain, removes 15 rage and guards the attempted action for five seconds. Ringing the bell clears the guard.

SNEAK_STEPS maps zero-based campaign level indices to actions that require cover. The drops dictionary maps action IDs to target slots in the same location. The room stores the most recent action ID for each changed prop so a drag can update another object, such as adding oats to the trolley. PLANS in main.gd overrides the original objectives for zero-based levels 2, 4 and 5. DATE holds the date-night sequence. Timers begin on the first correct action. Special modes append IDs 4–8 after the original four, retaining existing save keys. Couples Chaos uses the winning time for the personal best. Tests in tests/stealth.gd exercise both winning and losing paths without touching user saves.

## Holiday chapter

CHAPTERS, CHAPTER_ROOMS, LEVEL_START and MEDAL_START in main.gd define the pages and their zero-based boundaries. Keep existing indices stable for saved stars and medals. Action 61 sets packed for the round. This flag follows the player between locations and resets on restart. The airport suitcase and the resort beach use the same gnome drawing in ink.gd. Keith on tour requires both the Excess Baggage and VIP Juice combos in order.

## Flat-pack finale

In level 28, perform Some Assembly Missing followed by Shelf Destruction, then tap the tiny pencil. Rage stops at 99 until the last step. The results screen sums the best star rating saved for each campaign level.
