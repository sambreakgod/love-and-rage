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
		for id in game.plan+[0,1,18,19,4,9,12]:
			if game.watch.alert>=48 or game.SNEAK_STEPS.get(i)==id: game.tactic()
			if game.screen!="run": break
			game.location=int(id/9)
			var base=game.holds.find_key(id) if id in game.holds.values() else id
			game.prank(base%9,id!=base or id==1)
		print("Level ",i+1," moves ",game.moves," stars ",game.stars)
		if game.screen!="boom" or game.stars!=3:
			quit(1)
			return
	var maximum=game.rules.levels.size()*3
	if game.verdict!="Campaign complete!  %d / %d stars"%[maximum,maximum]:
		printerr("Unexpected finale: ",game.verdict)
		quit(1)
		return
	print(game.verdict)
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
	game.activate("mode2")
	for person in game.rules.personalities.size():
		game.persona=person
		var profile=game.rules.personalities[person]
		var before=game.data.coins
		var reward=0 if person in game.data.secrets else 10
		for gender in 2:
			game.activate("sex"+str(gender))
			game.start()
			var expected=game.rules.secret_bonus
			for id in profile[4]:
				var base=game.holds.find_key(id) if id in game.holds.values() else id
				game.location=int(id/9)
				game.prank(base%9,id!=base or id==1)
				expected+=game.rules.actions[id][1]+(8 if id in profile[2] else 0)
			if game.rage!=expected or game.reaction!=profile[5] or game.data.coins!=before+reward:
				printerr("Incorrect weakness for ",profile[0],game.history,game.rage," expected ",expected,game.reaction,game.data.coins,before)
				quit(1)
				return
			game.rage=65
			game.stage=3
			game.prank(0,false)
		game.activate("next")
		if game.persona!=(person+1)%game.rules.personalities.size():
			quit(1)
			return
	print(game.data.secrets.size()," secrets tested with both partners")
	quit(0 if played.size()==game.rules.actions.size() else 1)
