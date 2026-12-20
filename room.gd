extends "res://ink.gd"
var room=0
var packed=false
var changed={}
var drag=-1
var cursor=Vector2.ZERO
const names=["TV","Remote","Crisps","Cushion","Socks","Stereo","Lamp","Cupboard","Tea","Biscuit","Plates","Fridge","Cake","Pan","Duvet","Alarm","Light","Clothes","Snore","Curtains","Pillow","Seat","Roll","Towel","Toothpaste","Duck","Suds","Shower","Trolley","Cereal","Scanner","List","Banana","Tannoy","Receipt","Menu","Chips","Burger","Phone","Bell","Cake","Bill","Case","Gnome","Gates","Pillow","Headphones","Seat","Quiz","Sunbed","Towel","Juice","Parasol","Flamingo","Ball","Radio","Tent","Boots","Fire","Marshmallow","Guitar","Lantern","Map","Pudding","Gravy","Gift","Sprout","Cracker","Crown","Roasties","Cake","Keith","Speaker","Mic","Bouquet","Camera","Confetti","Sofa","Manual","Shelf","Screws","Pencil","Lamp","Tape"]
const coords=[
[135,204,275,610,479,610,207,443,549,746,134,339,608,217],
[121,173,249,609,432,618,554,745,601,236,129,744,119,344],
[346,515,111,346,602,266,537,729,180,724,140,174,186,456],
[132,586,104,337,589,369,572,694,292,525,447,526,151,166],
[176,570,109,319,560,531,600,296,368,593,115,151,528,714],
[111,292,117,554,317,552,594,296,584,704,523,541,273,712],
[165,599,559,592,119,173,328,700,593,192,572,393,133,378],
[152,565,356,700,555,621,571,217,119,267,361,533,602,402],
[135,351,134,645,345,604,547,675,598,375,125,157,587,158],
[150,553,355,558,587,252,521,554,559,718,128,304,257,715],
[138,557,359,576,588,296,552,554,119,287,207,717,490,710],
[158,514,367,594,578,336,570,629,174,714,110,251,388,736]]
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
	if room==10: wedding()
	elif room==11: furniture()
	elif room==8: campsite()
	elif room==9: christmas()
	elif room==6: airport()
	elif room==7: resort()
	elif room==4: market()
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
			42: item.extra=packed
			43: item.modulate.a=.32 if packed else 1.
			47: item.extra=changed.get(45)==62
			49: item.extra=changed.get(50)==70
			51: item.extra=changed.get(52)==71
			56: item.extra=changed.get(57)==79
			59: item.extra=changed.get(59)==80
			63: item.extra=changed.get(64)==88
			65: item.extra=changed.get(66)==89
			70,71: item.extra=changed.get(71)==97
			72: item.extra=changed.get(73)==98
			77,78: item.extra=changed.get(78)==106
			79: item.extra=changed.get(80)==107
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

func airport():
	draw_rect(Rect2(0,0,720,800),Color("#92dffc"))
	box(360,380,724,187,"#7791ac",0,0)
	for x in range(0,720,95): line([x,332,x+52,332],W,6)
	poly([205,252,173,163,212,163,265,224,461,224,506,246,458,267,236,267],W,5)
	poly([298,248,376,184,409,184,361,248],B,4)
	for x in range(260,458,24): oval(x,237,6,6,K)
	for x in [15,247,474,705]: box(x,207,15,406,"#5c6584",2,3)
	box(360,600,730,410,"#bbcde5",0)
	for i in range(-3,4): line([360+i*84,403,360+i*174,800],"#8faac8",4)
	for y in [473,587,730]: line([0,y,720,y],"#8faac8",5)
	box(360,116,189,65,K,10)
	label("GATE 7",360,116,34,Y)
	for x in [130,573]: oval(x,473,99,15,"#899bb4")
	oval(165,711,112,16,"#899bb4")
	oval(559,686,76,11,"#899bb4")

func resort():
	draw_rect(Rect2(0,0,720,800),Color("#6bdcfa"))
	oval(370,161,63,63,Y,6)
	for x in [78,526]:
		oval(x,143,70,21,W)
		oval(x+34,131,39,27,W)
	box(360,337,724,233,"#18b7c9",0,0)
	for j in 4:
		for i in 6:
			var x=31+i*123+24*(j%2)
			line([x,241+j*43,x+19,246+j*43,x+57,242+j*43],"#8ef4e7",5)
	box(360,619,724,364,"#ffdb82",0,0)
	for i in 13: oval(i*60,436+sin(i)*10,42,14,W)
	for i in 33: oval(25+(83*i)%677,465+(67*i)%324,6,3,"#ecab54")
	line([18,470,48,303,55,147],K,37)
	line([18,470,48,303,55,147],"#bf733f",26)
	for a in [-1.,-.32,.35,1.]:
		oval(61+cos(a)*53,143+sin(a)*44,78,21,G,5,a)
	if packed:
		oval(460,724,47,12,"#e9a44d")
		gnome(460,673,.63)

func campsite():
	draw_rect(Rect2(0,0,720,800),Color("#393060"))
	oval(334,153,54,54,"#ffefa5")
	oval(353,140,47,47,"#393060")
	for j in 28:
		star(17+(j*167)%680,105+(j*57)%172,5+j%6,W,4,.32,0)
	poly([0,280,70,232,144,275,236,194,362,299,503,179,654,264,720,213,720,480,0,480],"#656292",4)
	for j in 10:
		var x=10+j*80
		var y=256+int(sin(j*7)*51)
		poly([x,y,x-48,y+102,x-27,y+102,x-75,439,x+75,439,x+27,y+102,x+48,y+102],"#164955",4)
	box(360,618,726,386,"#417d67",0)
	oval(350,621,349,159,"#8da35e")
	oval(350,631,265,114,"#d0a465")
	for i in 17:
		oval(346+115*cos(i*TAU/17),632+43*sin(i*TAU/17),21,15,"#81778a",4)
	for i in range(9):
		var x=26+81*i
		line([x-10,783,x-17,760,x,772,x+6,751],K,5)

func christmas():
	draw_rect(Rect2(0,0,720,800),Color("#196254"))
	for i in 18: box(i*42,244,12,490,"#22735c",0,0)
	box(360,257,264,310,"#f6b667",14)
	box(360,248,235,270,"#39487a",10)
	for i in 35: oval(252+i*41%218,134+i*47%233,4,4,W)
	line([360,118,360,373],W,11)
	line([253,221,470,221],W,11)
	for x in [119,602]:
		poly([x,122,x-99,309,x-67,309,x-115,444,x+115,444,x+67,309,x+99,309],G)
		star(x,137,39)
		for j in 7: oval(x+sin(j*13)*44,206+j*33,13,13,[R,Y,B][j%3],3)
	line([0,107,180,167,360,116,540,167,720,107],K,6)
	for i in 16: oval(24+45*i,128+abs(sin(i*PI/8+.2))*46,10,14,[Y,R,B,W][i%4],3)
	box(360,623,732,369,"#c5394f",22)
	for j in 11: box(j*73,629,21,342,"#e95361",0,0)
	box(360,550,730,152,"#fff0ca",0)
	oval(147,586,108,33,W,5)
	oval(261,730,102,53,W,5)
	# Gran and Uncle Len peer over the ends of the table.
	for x in [52,668]:
		var gran=x==52
		var skin="#fca86a" if gran else "#b76746"
		oval(x,391,46,49,skin,5)
		if gran:
			for i in 5: oval(x-36+i*18,349+abs(i-2)*6,15,15,W,3)
		else:
			poly([x-42,361,x-42,325,x-19,342,x,318,x+20,342,x+42,325,x+42,361],R,4)
		for side in [-1,1]:
			oval(x+side*18,389,15,16,W,4)
			oval(x+side*18+(5 if gran else -5),392,6,8,K)
		if changed.has(64) or changed.has(67):
			oval(x,419,9,12,K)
		else: line([x-11,414,x,419,x+11,414],K,4)

func wedding():
	draw_rect(Rect2(0,0,720,800),Color("#f8b6cf"))
	for x in range(0,721,60): box(x,222,24,444,"#ffccda",0,0)
	box(360,306,413,425,W,193,7)
	box(360,318,345,380,"#8ed6d4",163,5)
	for i in 13:
		var x=360+193*cos(i*PI/12)
		var y=281-157*sin(i*PI/12)
		oval(x,y,26,21,G,4,i*.3)
		oval(x,y,17,17,R if i%2 else W,4)
		oval(x,y,7,7,Y)
	for x in [51,669]:
		line([x,0,x,143],K,5)
		oval(x,156,33,34,Y,5)
		star(x,156,27,W,4,.34,0)
	box(360,635,734,403,"#da755e",5)
	for x in range(0,721,80): line([x,441,x,799],"#a75654",4)
	box(360,526,734,182,"#a56199",36)
	box(360,507,734,145,W,32)
	for x in range(45,721,90): oval(x,573,45,27,W,4)
	for x in [139,361,554]: oval(x,590,89,21,"#e8b8c9",3)
	for i in 36:
		var x=17+(i*43)%688
		var y=622+(i*71)%165
		line([x,y,x+7,y+sin(i)*9],[Y,B,W,R][i%4],6)

func furniture():
	draw_rect(Rect2(0,0,720,800),Color("#b3d8cf"))
	box(360,626,726,359,"#edba7d",1)
	for y in range(471,800,54): line([0,y,720,y],"#ca8857",4)
	for i in 7:
		var x=55+i*103
		line([x,0,x,445],"#8dbfb9",4)
	box(360,146,357,75,"#24514e",13)
	label("FOLD & FUSS",360,146,40,W)
	box(594,146,109,77,Y,11)
	label("£39",594,146,34)
	oval(367,637,310,139,"#f3876b",6)
	oval(367,637,281,112,"#ffb080",4)
	box(381,592,230,161,"#b78355",11)
	box(381,571,230,147,"#e6bc84",11)
	line([382,501,382,639],"#af794f",17)
	poly([25,708,86,708,86,684,132,724,86,763,86,738,25,738],W,4)
