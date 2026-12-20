extends "res://ink.gd"

var game
func _draw():
	var g=game
	if g.screen=="boom":
		var y=g.cy-(330 if g.wide else 441)
		box(g.cx,y,630,86,W,31,6,6)
		label(g.rules.personalities[g.persona][5],g.cx,y,32,K,0,0,0,582)
		return
	if g.screen!="run": return
	var t=0. if g.data.motion else g.lesson.age if g.lesson else g.clock
	var origin=g.space.position
	var x=1065 if g.wide else g.cx
	var y=696 if g.wide else 1230
	var target=g.suggestion()
	if g.lesson and g.lesson.step==g.Lesson.METER:
		hand(v(x+155,205 if g.wide else 160),t)
	elif target>=0 and int(target/9)==g.location:
		var base=g.holds.find_key(target) if target in g.holds.values() else target
		var source=origin+g.space.pos(base%9)
		var dest=source
		var hold=base!=target
		if base in g.drops and (base==1 or hold):
			dest=origin+g.space.pos(g.drops[base])
			guide(source,dest,t,false)
		else: guide(source,source,t,hold)
	elif target==-2:
		hand(v(x+123,y+4),t)
	elif target==-3:
		guide(origin+v(474,384),origin+v(235,384),t,false)
	elif target==-4:
		hand(v(x+251,y+4),t)
	elif target==-5:
		hand(v(x-251,y+4),t)
	if g.pressed and g.picked>=0 and g.space.drag<0 and (g.location*9+g.picked in g.holds or g.location*9+g.picked==1):
		draw_arc(g.down,55,-PI/2,TAU*min(1.,g.held/.46)-PI/2,36,Color(G),10,true)
	if g.feedback_age<1.45:
		var p=origin+g.feedback_pos
		p.x=clamp(p.x,124,596)
		p.y=max(126,p.y-64-(0 if g.data.motion else 47*g.feedback_age))
		label("+%d rage"%g.points,p.x,p.y,34,Y,7,3,-.06)
		if g.combo_active:
			label("COMBO  +%d"%g.rules.combo_bonus,origin.x+360,origin.y+392,44,Y,10,4,-.05)
		if !g.data.effects and !g.data.motion and g.feedback_age<.52:
			for i in 8:
				var a=v(0,1).rotated(i*PI/4)
				var hit=origin+g.feedback_pos+a*(38+110*g.feedback_age)
				star(hit.x,hit.y,14-23*g.feedback_age,Y if i%2 else W,4,.4,2)
func guide(a,b,t,hold):
	var beat=fmod(t,1.85)
	for p in [a] if a==b else [a,b]:
		var r=67+4*sin(t*5)
		draw_arc(p,r,0,TAU,48,Color(K),12,true)
		draw_arc(p,r,0,TAU,48,Color(Y if p==a else G),7,true)
	if a!=b:
		var dir=a.direction_to(b)
		for i in range(70,int(a.distance_to(b))-34,21):
			draw_circle(a+dir*i,6,Color(K))
			draw_circle(a+dir*i,4,Color(W))
		var tip=b-dir*39
		draw_polyline(PackedVector2Array([tip-dir.rotated(.6)*23,tip,tip-dir.rotated(-.6)*23]),Color(W),8,true)
	if game.pressed: return
	if hold:
		draw_arc(a,56,-PI/2,-PI/2+min(1.,beat)*TAU,40,Color(G),10,true)
	hand(a.lerp(b,smoothstep(.25,1.45,beat))+v(13,9),t)
func hand(p,t):
	var x=p.x
	var y=p.y+6*sin(t*7)
	if p.y>1160 or (game.wide and p.y>670): y-=40
	for c in [K,W]:
		var w=10 if c==K else 0
		for i in 4:
			line([x+i*14,y+(0 if !i else 19+i*4),x+i*14,y+51],c,16+w)
		line([x-19,y+32,x+10,y+61,x+29,y+62],c,19+w)
		oval(x+20,y+52,26+w*.5,23+w*.5,c)
	line([x-3,y+31,x+4,y+39],K,3)
