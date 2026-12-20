extends "res://ink.gd"
var room=0
var changed={}
var drag=-1
var cursor=Vector2.ZERO
const names=["TV","Remote","Crisps","Cushion","Socks","Stereo","Lamp","Cupboard","Tea","Biscuit","Plates","Fridge","Cake","Pan","Duvet","Alarm","Light","Clothes","Snore","Curtains","Pillow","Seat","Roll","Towel","Toothpaste","Duck","Suds","Shower","Trolley","Cereal","Scanner","List","Banana","Tannoy","Receipt","Menu","Chips","Burger","Phone","Bell","Cake","Bill"]
const coords=[
[135,204,275,610,479,610,207,443,549,746,134,339,608,217],
[121,173,249,609,432,618,554,745,601,236,129,744,119,344],
[346,515,111,346,602,266,537,729,180,724,140,174,186,456],
[132,586,104,337,589,369,572,694,292,525,447,526,151,166],
[176,570,109,319,560,531,600,296,368,593,115,151,528,714],
[111,292,117,554,317,552,594,296,584,704,523,541,273,712]]
func pos(i):
	if room==3 and i==2 and changed.has(23): return v(337,702)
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
	if room==4: market()
	elif room==5: diner()
	elif room==3: bathroom()
	else: household()
	for i in 7:
		if i==drag: continue
		var p=pos(i)
		var id=room*7+i
		var on=changed.has(id)
		var item=get_child(i)
		item.position=p+v(0,9 if on else 0)
		item.rotation=.14 if on else 0.
		if id==23 and on: item.rotation=1.42
		item.modulate=Color.WHITE
		if on:
			match id:
				1: item.modulate.a=.26
				3,10,17,20: item.rotation=-.45
				14: item.position.y+=40
				18: item.rotation=.42
				2,9: item.modulate.a=.55
		item.extra=false
		match id:
			28: item.extra=changed.get(29)==43
			30: item.extra=changed.get(32)==44
			36,37: item.extra=changed.get(36)==52
			40: item.extra=changed.get(38)==53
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
func household():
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

func bathroom():
	draw_rect(Rect2(0,0,720,800),Color("#427d9d"))
	for row in 10:
		for col in 9:
			var tile=["#a4ece8","#92dfe6"][(row+col)%2] if row<7 else ["#66bed0","#5cb3c1"][(row+col)%2]
			box(40+80*col,40+80*row,76,76,tile,6,0)
	oval(361,717,204,61,"#fa7790",5)
	oval(361,717,175,45,"#ff9bab")
	box(364,234,256,301,W,90)
	box(364,234,227,276,"#74cef1",78)
	line([276,201,338,134],W,13)
	line([309,204,355,155],W,6)
	line([493,298,680,298],K,19)
	line([493,298,680,298],W,9)
	box(368,516,357,184,W,78)
	box(368,474,378,101,B,50)
	box(368,506,389,43,W,20)
	box(589,575,187,103,"#3985aa",21)
	box(589,531,211,49,W,19)
	if changed.has(26):
		for i in 14:
			oval(217+i*23,462-abs(sin(i*2.))*28,24,26,W,3)

func market():
	draw_rect(Rect2(0,0,720,800),Color("#87dcce"))
	for row in 4:
		for col in 6:
			box(60+col*120,450+row*102,119,101,"#ffedc7" if (row+col)%2 else "#e5d3a5",1,0)
	box(360,305,712,262,"#217789",5)
	for row in 3:
		for col in 15:
			var x=32+col*47
			var y=222+row*82
			var c=["#fa8672",Y,"#80e591","#ba99fa"][int(col/3+row)%4]
			box(x,y,39,63,c,7,3)
			box(x,y,35,24,W,2,0)
			oval(x,y,9,9,c)
		box(360,253+row*82,716,14,W,2,3)
	box(359,129,292,70,R,16)
	label("SAVE • SAVE",359,128,35,W,4)
	box(573,613,247,171,"#289698")
	box(571,571,267,45,"#88e1d9")
	box(599,295,154,205,Y,10)
	if changed.get(32)==44:
		label("BEEP!",408,462,35,Y,6,2,-.12)

func diner():
	draw_rect(Rect2(0,0,720,800),Color("#703654"))
	for i in 12: box(i*64,288,29,400,"#91445e",0,0)
	box(360,252,347,319,"#fdb153",80)
	box(360,252,319,291,"#393966",70)
	oval(450,171,36,36,W)
	for i in 6:
		box(236+i*49,351,46,105+i%3*46,K,3,0)
		star(249+i*43,158+i%3*37,8,Y,4,.4,0)
	for x in [108,612]:
		line([x,0,x,125],K,10)
		oval(x,157,39,36,W,4)
		poly([x-67,159,x-33,107,x+33,107,x+67,159],Y,5)
	box(360,470,735,207,"#ee5364",50)
	for x in range(30,720,60): oval(x,405,7,7,"#af364e")
	box(360,646,745,329,"#fff3d2",58)
	for i in 10:
		draw_rect(Rect2(i*76,486,38,314),Color("ee445438"))
	for i in 4:
		draw_rect(Rect2(0,509+i*76,720,38),Color("ee445438"))
	for x in [116,317,523]: oval(x,584,89,38,W,5)
