extends "res://ink.gd"
var room=0
var packed=false
var changed={}
var drag=-1
var cursor=Vector2.ZERO
const names=["TV","Remote","Crisps","Cushion","Socks","Stereo","Lamp","Cupboard","Tea","Biscuit","Plates","Fridge","Cake","Pan","Duvet","Alarm","Light","Clothes","Snore","Curtains","Pillow","Seat","Roll","Towel","Toothpaste","Duck","Suds","Shower","Trolley","Cereal","Scanner","List","Banana","Tannoy","Receipt","Menu","Chips","Burger","Phone","Bell","Cake","Bill","Case","Gnome","Gates","Pillow","Headphones","Seat","Quiz","Sunbed","Towel","Juice","Parasol","Flamingo","Ball","Radio","Tent","Boots","Fire","Marshmallow","Guitar","Lantern","Map","Pudding","Gravy","Gift","Sprout","Cracker","Crown","Roasties","Cake","Keith","Speaker","Mic","Bouquet","Camera","Confetti","Sofa","Manual","Shelf","Screws","Pencil","Lamp","Tape"]
const coords=[
[137,190,258,609,475,602,175,417,553,736,106,319,602,202],
[115,179,241,567,391,577,555,636,609,244,106,614,119,344],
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
const PLATES=[preload("res://art/home.png"),preload("res://art/travel.png"),preload("res://art/seasons.png")]
static func illustrate(canvas,index,rect):
	var sheet=PLATES[int(index/4)]
	var cell=sheet.get_size()/2
	var src=Rect2(Vector2(index%2,int(index%4/2))*cell,cell).grow(-3)
	canvas.draw_texture_rect_region(sheet,rect,src)

var time=0.
var low_fx=false
var quiet=false
var bumps={}
var contact=-1
func impact(source,destination):
	bumps[source]=0.
	bumps[destination]=0.

func animate(dt,reduced,simple,selected):
	quiet=reduced
	low_fx=simple
	if !quiet: time+=dt
	contact=selected
	for i in bumps.keys():
		bumps[i]+=dt
		if bumps[i]>.5: bumps.erase(i)
	for i in 7:
		var obj=get_child(i)
		var bounce=sin(bumps[i]*19)*exp(-bumps[i]*6)*.38 if bumps.has(i) else 0.
		var z=1.12 if drag==i else .92 if contact==i else 1.
		var wave=0. if quiet else sin(time*2+i*3)*.018+bounce
		obj.scale=v(z+wave,z-wave)
		var frame=0 if quiet or low_fx else int(time*10)
		if obj.frame!=frame and obj.id in [0,5,8,11,15,27,30,39,44,51,58,61,72,82]:
			obj.frame=frame
			obj.queue_redraw()
		obj.get_child(0).scale=Vector2.ONE*(1. if quiet or low_fx else 1.+.18*sin(time*4+i))
		if drag==i: obj.position=cursor
		obj.z_index=5 if drag==i else 2

func _draw():
	illustrate(self,room,Rect2(0,0,720,800))
	draw_rect(Rect2(0,0,720,800),Color("30193221"))
	if room==9: relatives()
	if room==7 and packed: gnome(460,673,.63)
	if room==11:
		box(362,139,272,61,K)
		label("FOLD & FUSS",362,139,30,Y)
	if room==3 and changed.has(26):
		for i in 14: oval(217+i*23,462-abs(sin(i*2.))*28,24,26,W,3)
	for i in 7:
		var at=pos(i)
		oval(at.x,at.y+54,71,17,"#260c2442")
		oval(at.x,at.y+54,56,12,"#260c242b")
	for i in 7:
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
			3: item.extra=changed.has(1)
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
		item.get_child(0).visible=!on
		item.id=id
		item.on=on
		item.queue_redraw()
	if drag>=0:
		get_child(drag).position=cursor
		get_child(drag).z_index=5
	for i in 7:
		if drag!=i: get_child(i).z_index=2
	get_child(7).queue_redraw()

func _ready():
	for i in 7: add_child(preload("res://item.gd").new())
	var table=Node2D.new()
	add_child(table)
	table.z_index=1
	table.draw.connect(draw_table)

# The same texture crop conceals the partner's legs behind each table.
func draw_table():
	var edge={1:529,5:513,9:490,10:490}.get(room)
	if edge==null: return
	var layer=get_child(7)
	var sheet=PLATES[int(room/4)]
	var cell=sheet.get_size()/2
	var src=Rect2(Vector2(room%2,int(room%4/2))*cell,cell).grow(-3)
	var crop=src.size.y*edge/800.
	src.position.y+=crop
	src.size.y-=crop
	var rect=Rect2(0,edge,720,800-edge)
	layer.draw_texture_rect_region(sheet,rect,src)
	layer.draw_rect(rect,Color("30193221"))
	for i in 7:
		var at=pos(i)
		if at.y>edge:
			layer.draw_set_transform(at+v(0,52),0,v(1,.22))
			layer.draw_circle(Vector2.ZERO,68,Color("260c2442"))
	layer.draw_set_transform(Vector2.ZERO)

func relatives():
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
