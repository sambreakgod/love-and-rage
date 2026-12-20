extends SceneTree

var game
var failures=0

func check(ok, name):
	if !ok:
		failures+=1
		printerr("FAIL ",name)
	else: print("PASS ",name)

func play(mode):
	game.activate("mode"+str(mode))
	game.persona=0
	game.start()

func act(id):
	var base=game.holds.find_key(id) if id in game.holds.values() else id
	game.location=int(base/9)
	game.prank(base%9,base!=id or id==1)

func _initialize():
	call_deferred("run")

func run():
	game=load("res://main.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	play(1)
	game.patrol_x=65
	act(0)
	check(game.watch.alert==12,"quiet side reduces detection")
	play(1)
	act(5)
	act(5)
	check(game.watch.incoming>0 and game.history.is_empty(),"repetition triggers counter")
	game.activate("pause")
	game._process(3.)
	check(game.watch.incoming==2.,"pause freezes throw")
	game.activate("resume")
	game.tactic()
	check(game.watch.dodges==1 and game.watch.incoming==0,"dodge")
	act(5)
	act(5)
	game.tick_round(2.1)
	var previous=game.moves
	act(5)
	check(game.moves==previous and game.watch.guarded==5,"missed dodge protects object")
	game.tactic()
	act(5)
	act(2)
	check(game.watch.window==0 and game.watch.alert==0 and game.moves==previous+2,"bell protects two actions")
	game.tactic()
	check(game.watch.window==0,"bell cooldown")
	play(0)
	game.activate("lv2")
	game.start()
	act(7)
	act(0)
	act(1)
	check(game.goal==2 and game.screen=="run","remote needs distraction")
	game.elapsed=11
	game.tick_round(.1)
	check(game.goal==0 and game.history.is_empty(),"expired plan resets")
	play(4)
	act(5)
	act(5)
	check(game.screen=="lost","spotted ends stealth round")
	play(4)
	for id in [0,3,4,6,9]:
		if id==4: game.tactic()
		act(id)
	check(game.screen=="boom" and game.used.size()==5,"five different pranks")
	play(5)
	for turn in [1,2]:
		game.elapsed=10-turn
		for id in [0,1,18,19]:
			if id==18: game.tactic()
			act(id)
		if turn==1:
			check(game.screen=="pass","player handoff")
			game.activate("second")
	check(game.screen=="boom" and game.verdict.begins_with("Player 2"),"faster player wins")
	play(6)
	game.tick_round(4.)
	game.tick_round(2.)
	check(game.screen=="lost","revenge hit loses")
	play(6)
	for i in 5:
		game.tick_round(5.)
		game.tactic()
		game.tick_round(.01)
	check(game.screen=="boom" and game.watch.dodges==5,"five dodges win")
	play(7)
	act(6)
	act(11)
	check(game.goal==0,"wrong date sequence resets")
	play(7)
	for id in game.DATE:
		if id==16: game.tactic()
		act(id)
	check(game.screen=="boom" and game.goal==5,"date chain")
	play(8)
	for i in 3: act(5)
	check(game.screen=="lost","three misses lose")
	play(8)
	act(game.last_nerve)
	check(game.screen=="boom" and game.stars==3,"find the last nerve")
	for level in [12,14,16,18,20,22,24,26]:
		game.activate("mode0")
		game.activate("lv"+str(level))
		game.start()
		act(game.plan[0])
		act(game.plan[1])
		check(game.goal==1 and game.moves==1,"partner protects outing target "+str(level+1))
		game.tactic()
		act(game.plan[1])
		check(game.goal==2 and game.watch.cover==1,"distraction opens target "+str(level+1))
	game.activate("outing_demo")
	for source in game.drops:
		game.start()
		game.location=int(source/9)
		game.space.room=game.location
		var event=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=true
		event.position=game.space.to_global(game.space.pos(source%9))
		game._input(event)
		event.pressed=false
		event.position=game.space.to_global(game.space.pos(game.drops[source]))
		game._input(event)
		check(game.history==[game.holds.get(source,source)],"outing drag "+str(source))
	game.chapter=2
	game.activate("outing_demo")
	check(game.location==6 and !game.packed,"holiday shortcut starts at airport")
	act(54)
	act(61)
	game.activate("right")
	check(game.location==7 and game.packed,"Keith travels to resort")
	game.start()
	check(game.location==6 and !game.packed,"restart clears luggage")
	game.chapter=4
	game.activate("outing_demo")
	check(game.location==10,"finale shortcut opens wedding")
	game.activate("right")
	check(game.location==11,"shop follows wedding")
	game.activate("right")
	check(game.location==0,"shop wraps to living room")
	game.activate("mode0")
	game.activate("lv27")
	game.start()
	act(99)
	act(106)
	game.tactic()
	act(101)
	act(107)
	check(game.rage==99 and game.goal==4 and game.screen=="run","final prank required at 99 percent")
	act(103)
	check(game.screen=="boom" and game.stars==3,"finish the five-step finale")
	quit(1 if failures else 0)
