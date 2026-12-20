extends RefCounted

# One instruction at a time. Practice uses the real props and rewards formula,
# but freezes time pressure and never writes campaign results.
enum {INTRO, TV, METER, REMOTE, COMBO, HOLD, SWIPE, BELL, TEA, RETURN, NOISE, DODGE, FINISH, DONE}
const PROMPTS=[
	"Annoy your partner to 100% rage!",
	"Tap the TV to change channels",
	"Tap the rage bar at the top",
	"Drag the remote to the star cushion",
	"Two linked pranks scored a combo!",
	"Hold the crisps, then let go",
	"Swipe left to the kitchen",
	"Tap Ring bell to distract them",
	"Tap the tea while they’re away",
	"That prank was safe!",
	"Bang the pan to get caught",
	"Tap DODGE to avoid the pillow",
	"Tap the pan again to hit 100%"
]
const EXPLAIN=[
	"Every prank fills the top bar.",
	"Find the glowing ring.",
	"The TV added 16 rage. Aim for 100%.",
	"Touch the remote and slide it up.",
	"Match Day Madness adds 23 bonus rage.",
	"Hold for half a second for a new prank.",
	"Start on the dotted line.",
	"Full suspicion means trouble!",
	"The bell covers two pranks for five seconds.",
	"See how suspicion stayed at zero?",
	"They’re back! Loud pranks raise suspicion.",
	"In a real round you have two seconds.",
	"A hit would have cost you 15 rage."
]
const ACTIONS={TV:0, REMOTE:1, HOLD:8, TEA:10, NOISE:15, FINISH:15}
var step=INTRO
var age=0.
var error=""
func advance():
	step+=1
	age=0.
	error=""
func accept(id,dragged):
	if id==ACTIONS.get(step,-1) and (step!=REMOTE or dragged):
		return true
	error="Slide all the way to the star" if step==REMOTE else "Keep pressing until the ring fills" if step==HOLD else "Try the frying pan on the left" if step in [NOISE,FINISH] else "Try the highlighted object or button."
	return false
