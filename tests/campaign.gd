extends SceneTree
func _initialize():
	call_deferred("run")

func run():
	var game=load("res://main.tscn").instantiate()
	game.testing=true
	root.add_child(game)
	var played={}
	for i in 10:
		game.activate("lv"+str(i))
		game.start()
		var lv=game.rules.levels[i]
		for id in lv[3]+[0,1,18,19,4,9,12]:
			if game.screen!="run": break
			game.location=int(id/9)
			game.prank(2 if id==16 else id%9,id in [1,16])
		print("Level ",i+1," moves ",game.moves," stars ",game.stars)
		if game.screen!="boom" or game.stars!=3:
			quit(1)
			return
	if game.data.found.size()!=5:
		quit(1)
		return
	for room in 3:
		for slot in 7:
			for alt in [true,false]:
				game.start()
				game.location=room
				game.prank(slot,alt)
				if game.history: played[game.history[0]]=true
	print(played.size()," interactions, ",game.data.found.size()," medals")
	quit(0 if played.size()==27 else 1)
