extends "res://ink.gd"
var room=0
var changed={}
var drag=-1
var cursor=Vector2.ZERO
const names=["TV","Remote","Crisps","Cushion","Socks","Stereo","Lamp","Cupboard","Tea","Biscuit","Plates","Fridge","Cake","Pan","Duvet","Alarm","Light","Clothes","Snore","Curtains","Pillow"]
const coords=[
[135,204,275,610,479,610,207,443,549,746,134,339,608,217],
[121,173,249,609,432,618,554,745,601,236,129,744,119,344],
[346,515,111,346,602,266,537,729,180,724,140,174,186,456]]
func pos(i):
	return v(coords[room][i*2],coords[room][i*2+1])
func hit(p):
	var best=-1
	var dist=86
	for i in 7:
		var dd=pos(i).distance_to(p)
		if dd<dist:
			dist=dd
			best=i
	return best
func _draw():
	draw_rect(Rect2(0,0,720,800),Color(["#ffbf84","#98e0d7","#ab9df0"][room]))
	for i in 16:
		draw_rect(Rect2(i*48,0,16,530),Color("ffffff22"))
	box(360,654,730,315,"#dd865b",0)
	for i in 6: line([0,520+i*55,720,520+i*55],"#b36852",4)
	box(360,510,730,30,W,1)
	oval(360,682,322,102,"#f67b67",6)
	oval(360,682,285,85,"#ffad73")
	box(363,168,164,143,W,7)
	box(363,168,137,119,"#72def7",3)
	oval(389,149,19,19,Y)
	poly([298,219,339,157,369,194,390,180,428,219],"#56b78d",3)
	if room!=1:
		box(359,447,578,223,"#b34950" if !room else "#473c78",47)
		box(359,419,568,184,"#fc6863" if !room else "#7669cf",45)
		box(360,515,636,99,"#ee5755" if !room else W,34)
		for x in [84,636]: box(x,468,87,157,"#ff8271" if !room else "#8675ef",33)
	else:
		box(360,466,709,194,"#42b5b4",5)
		for x in [93,269,445,621]:
			box(x,470,160,143,"#64cec4")
			oval(x,428,10,10,Y,4)
	if room!=2:
		box(360,631,490,108,"#984a41",41)
		box(360,608,498,98,"#ffc26c",39)
	for i in 7:
		if i==drag: continue
		var p=pos(i)
		var id=room*7+i
		var on=changed.has(id)
		var item=get_child(i)
		item.position=p+v(0,9 if on else 0)
		item.rotation=.14 if on else 0.
		item.modulate=Color.WHITE
		if on:
			match id:
				1: item.modulate.a=.26
				3,10,17,20: item.rotation=-.45
				14: item.position.y+=40
				18: item.rotation=.42
				2,9: item.modulate.a=.55
		item.id=id
		item.on=on
		item.queue_redraw()
	if drag>=0:
		get_child(drag).position=cursor
		get_child(drag).z_index=5
	for i in 7:
		if drag!=i: get_child(i).z_index=0
func _ready():
	for i in 7: add_child(preload("res://item.gd").new())
