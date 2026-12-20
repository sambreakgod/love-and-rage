# Last Nerve · Sam's guide

## How a round works

The player can choose either partner with any of the three profiles. Campaign assigns the profile per level. Speed Rage records the fastest finish, Sandbox removes cooling and defences, and Daily Challenge cycles through twelve room and profile pairs using the UTC day at launch. You can leave the starting room in every mode. Sandbox rounds restart from the results screen.

The sparkles mark touch targets. Green dots show objects already used. Hold the TV, crisps, plates, biscuit, alarm, Zzz, duck or shower for an alternate action. Hide the remote by holding it or dragging it to the cushion. Dunk by holding the biscuit or dragging it into the tea.

| Medal | Consecutive actions |
| --- | --- |
| Match Day Madness | Change channel → hide remote |
| Domestic Disaster | Scatter socks → open cupboard → abandon dishes |
| Tea Travesty | Make weak tea → dunk biscuit |
| Sleep Saboteur | Steal duvet → goose alarm |
| Midnight Disco | Lights on → play bad music |
| Royal Flush | Lift the toilet seat → use the last roll |
| Bubble Trouble | Tap the suds → drag the duck to the suds or hold the duck |

Changing rooms preserves combo history. A different prank breaks the sequence. Campaign objectives use ordered steps and allow intervening pranks. If rage fills too soon it stops at 99 until you finish the steps.

## Tuning

Edit rules.tres with Godot closed or use the Inspector. The rules.gd resource defines the following arrays. IDs start at zero and saved data uses their positions, so append content or migrate saves before reordering.

* Each action holds a label, rage points and a reaction. Nine consecutive IDs belong to each room. The first seven map to visible slots and the last two are hold actions. Increase the second value of Change channel from 16 to 20 to make the TV more powerful.
* Each personality holds a name, clue, list of sensitive action IDs and a line of dialogue. Sensitive actions add eight points before the repeat penalty. main.gd divides by one plus 1.5 times prior uses and rounds down. Tidying resets use counts.
* Each combo pairs a medal name with an ordered action list. The default bonus is 23 rage. Discovery adds ten coins once. The handbook currently lays out seven rows.
* A level stores title, starting room, personality, ordered objectives and the three-star move limit. Every two moves over par cost one star, beginning with the first extra move. One star is guaranteed on success. Wins award ten coins per star. The level grid has twelve positions.

The five mood ranges end at 20, 40, 60, 80 and 100. After five idle seconds decay starts at 1.4 points per second. In main.gd, defend() schedules tidying and calming, later adding short departures and counter-pranks. Alternate campaign levels finish with a spin or bounce. The partner scene draws the face, hair, fists and clothes. ink.gd supplies the drawing functions. room.gd owns coordinates and hit testing, and item.gd draws each prop. Keep these in sync when moving a target. Run the campaign test after tuning, then try gestures in the Web build. Tests use an in-memory save.

## Scope and extensions

This beta focuses on four household rooms. Outings, remaining seven profiles and expanded unlock trees are future content. All beta rooms and personalities are available for free play immediately. The wardrobe spends earned coins only. No ad SDK, paid packs, analytics or payment processing is connected. Keep the campaign independent of optional purchases. A future rewarded hint can reveal the next missing combo step in the handbook. Handle store entitlements separately from the editable local JSON save.
