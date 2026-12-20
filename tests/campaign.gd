extends SceneTree
func _initialize():
	call_deferred("run")

func run():
	var game=load("res://main.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	var played={}
	for i in game.rules.levels.size():
		game.activate("lv"+str(i))
		game.start()
		var lv=game.rules.levels[i]
		for id in lv[3]+[0,1,18,19,4,9,12]:
			if game.screen!="run": break
			game.location=int(id/9)
			var base=game.holds.find_key(id) if id in game.holds.values() else id
			game.prank(base%9,id!=base or id==1)
		print("Level ",i+1," moves ",game.moves," stars ",game.stars)
		if game.screen!="boom" or game.stars!=3:
			quit(1)
			return
	if game.data.found.size()!=game.rules.combos.size():
		quit(1)
		return
	for room in game.rooms.size():
		for slot in 7:
			for alt in [true,false]:
				game.start()
				game.location=room
				game.prank(slot,alt)
				if game.history: played[game.history[0]]=true
	print(played.size()," interactions, ",game.data.found.size()," medals")
	# Replay the bathroom combo using a long press through the input handler.
	game.activate("lv11")
	game.start()
	game.space.room=game.location
	game.prank(5,false)
	var press=InputEventMouseButton.new()
	press.button_index=MOUSE_BUTTON_LEFT
	press.position=game.space.to_global(game.space.pos(4))
	press.pressed=true
	game._input(press)
	game.held=.6
	press.pressed=false
	game._input(press)
	if game.history!=[32,34] or game.goal!=2:
		quit(1)
		return
	quit(0 if played.size()==game.rules.actions.size() else 1)
