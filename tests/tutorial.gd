extends SceneTree

var game
var failures=0
const Lesson=preload("res://lesson.gd")

func _initialize():
	call_deferred("run")

func check(condition,title):
	if condition:
		print("PASS ",title)
	else:
		failures+=1
		printerr("FAIL ",title)

func click(pos,duration=0.,delta=Vector2.ZERO):
	var event=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.position=game.to_global(pos)
	event.pressed=true
	game._input(event)
	game.held=duration
	event.pressed=false
	event.position=game.to_global(pos+delta)
	game._input(event)

func use(slot,duration=0.,delta=Vector2.ZERO):
	game.space.room=game.location
	click(game.space.position+game.space.pos(slot),duration,delta)

func run():
	game=load("res://main.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	game.set_process(false)
	check(!game.data.tutorial,"new profile needs tutorial")
	var old=JSON.parse_string('{"coins":131,"stars":{"0":3,"1":2},"found":[0,7],"secrets":[3],"skin":2,"skins":[0,2],"sound":false,"girl":true,"record":{"0-1":3.2}}')
	var recent={"written":12,"coins":171}
	check(game.newest(old,recent)==recent and game.newest(recent,old)==recent,"prefer newer write across reloads")
	check(game.newest(old,null)==old,"missing web cache keeps original file")
	game.restore(old)
	check(game.data.tutorial and !game.data.music and !game.data.sound,"legacy profile and mute respected")
	check(7 in game.data.found and 2 in game.data.skins and 3 in game.data.secrets,"JSON indices restored")
	var original=JSON.stringify(game.data)
	game.activate("tutorial")
	game.activate("skip")
	check(game.screen=="home" and JSON.stringify(game.data)==original,"skip preserves old progress")
	game.activate("tutorial")
	game.activate("lesson_settings")
	game.activate("back")
	check(game.screen=="run" and game.lesson.step==Lesson.INTRO,"practice settings return to same instruction")
	game.activate("continue")
	use(2)
	check(game.moves==0 and game.lesson.step==Lesson.TV,"ignore unrelated prank")
	use(0)
	check(game.rage==16 and game.lesson.step==Lesson.METER,"channel and meter")
	game.activate("meter")
	use(1,.6)
	check(game.lesson.step==Lesson.REMOTE,"practice requires a real drag")
	use(1,.1,game.space.pos(3)-game.space.pos(1))
	check(game.rage==57 and game.combo_active and game.lesson.step==Lesson.COMBO,"drag and combo bonus")
	game.activate("continue")
	use(2,.3)
	check(game.lesson.step==Lesson.HOLD,"short tap cannot replace hold")
	use(2,.6)
	check(game.lesson.step==Lesson.SWIPE and game.rage==77,"hold crisps")
	click(game.space.position+Vector2(474,384),.2,Vector2(-239,0))
	check(game.location==1 and game.lesson.step==Lesson.BELL,"swipe to kitchen")
	game.activate("tactic")
	game._process(16.)
	use(1)
	check(game.watch.alert==0 and game.watch.cover==1 and game.rage==93,"untimed cover practice")
	game.activate("continue")
	use(6)
	game._process(15.)
	check(game.watch.incoming>0 and game.lesson.step==Lesson.DODGE,"pillow waits for learner")
	game.activate("tactic")
	use(6)
	check(game.watch.dodges==1 and game.rage==100 and game.screen=="boom","dodge and tantrum")
	game._process(2.5)
	check(game.screen=="trained" and JSON.stringify(game.data)==original,"replay never changes wallet, stars, medals, records or outfit")
	game.activate("graduate")
	game.activate("lv2")
	game.start()
	game.space.room=0
	game._process(15.1)
	check(game.suggestion()==7,"idle hint for campaign hold")
	use(0,1.,Vector2(0,100))
	check(game.moves==0,"vertical slip cannot trigger hold")
	use(0,.2,Vector2(125,5))
	check(game.location==11 and game.moves==0,"swipe starting over TV never changes channel")
	game.activate("right")
	use(0,.6)
	use(0)
	game.tactic()
	use(1,.2,game.space.pos(3)-game.space.pos(1))
	check(game.screen=="boom" and game.data.stars["2"]==3 and game.data.stars["0"]==3,"new campaign win keeps old stars")
	game.activate("again")
	check(game.level==3 and game.screen=="run","next level unlocked")
	game.activate("lv0")
	game.start()
	use(0)
	var first_rage=game.rage
	game._process(25.)
	check(game.rage==first_rage and first_rage>16,"first level retains progress while learning")
	var press=InputEventMouseButton.new()
	press.button_index=MOUSE_BUTTON_LEFT
	press.position=game.space.to_global(game.space.pos(0))
	press.pressed=true
	game._input(press)
	var motion=InputEventMouseMotion.new()
	motion.position=press.position+Vector2(180,0)
	game._input(motion)
	press.pressed=false
	game._input(press)
	check(game.moves==1,"returning to touch origin after a swipe cannot trigger a tap")
	for key in ["music","effects","motion","vibration"]: game.activate(key)
	var saved=JSON.parse_string(JSON.stringify(game.data))
	game.restore(saved)
	check(game.data.music and !game.data.sound and game.data.vibration and game.data.motion and game.data.effects,"independent settings survive JSON round trip")
	quit(1 if failures else 0)
