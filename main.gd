extends "res://ink.gd"
const rules=preload("res://rules.tres")
const SAVE="user://nerve.json"
const modes=["Campaign","Speed Rage","Sandbox","Daily Challenge"]
const rooms=["Living room","Kitchen","Bedroom","Bathroom"]
const holds={0:7,2:8,11:16,12:17,19:25,22:26,31:34,33:35}
const drops={1:3,11:1,31:5}
var secret_used=false
var data={"secrets":[],"coins":0,"stars":{},"found":[],"skins":[0],"skin":0,"sound":true,"girl":false,"record":{}}
var screen="home"
var mode=0
var level=0
var persona=0
var location=0
var rage=0.
var elapsed=0.
var idle=0.
var moves=0
var history=[]
var used={}
var goal=0
var next_defence=10.
var away=0.
var reaction=""
var tip=""
var earned=0
var stars=0
var day=0
var buttons=[]
var down=Vector2.ZERO
var held=0.
var picked=-1
var pressed=false
var clock=0.
var wide=false
var cx=360.
var cy=640.
var partner=preload("res://partner.tscn").instantiate()
var second=preload("res://partner.tscn").instantiate()
var space=preload("res://room.tscn").instantiate()
var audio=AudioStreamPlayer.new()
var effects=Node2D.new()
var sun=Node2D.new()
var testing=false
var stage=0
var result_time=0.
func _ready():
	if !testing and FileAccess.file_exists(SAVE):
		var saved=JSON.parse_string(FileAccess.get_file_as_string(SAVE))
		if saved is Dictionary: data.merge(saved,true)
		# JSON numbers load as floats. Keep ID membership checks consistent.
		for field in ["skins","found","secrets"]:
			data[field]=data[field].map(func(id): return int(id))
	sun.z_index=-2
	sun.draw.connect(backdrop)
	for node in [sun,space,partner,second,audio,effects]: add_child(node)
	effects.draw.connect(overlay)
	day=int(Time.get_unix_time_from_system()/86400)
func save():
	if testing: return
	var file=FileAccess.open(SAVE,FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()
func beep(hz,duration=.13,end=1.7):
	if testing or !data.sound: return
	var stream=AudioStreamWAV.new()
	stream.mix_rate=22050
	var bytes=PackedByteArray()
	for i in int(duration*22050):
		var t=i/22050.
		bytes.append(int(55*sin(TAU*hz*t*(1+(end-1)*t/duration*.5))*(1-t/duration)))
	stream.data=bytes
	audio.stream=stream
	audio.play()
func _process(dt):
	clock+=dt
	var size=get_viewport_rect().size
	if wide!=(size.aspect()>1.23): sun.queue_redraw()
	wide=size.aspect()>1.23
	var zoom=min(size.x/(1440 if wide else 720),size.y/(810 if wide else 1280))
	scale=v(zoom,zoom)
	cx=720 if wide else 360
	cy=405 if wide else 640
	position=size/2-v(cx,cy)*zoom
	if pressed: held+=dt
	if screen=="run":
		elapsed+=dt
		idle+=dt
		away=max(0.,away-dt)
		if mode!=2:
			if idle>5: rage=max(0.,rage-dt*rules.decay)
			if elapsed>=next_defence and rage>20:
				defend()
		stage=clampi(ceili(rage/20)-1,0,4)
	if screen=="boom":
		result_time+=dt
		if result_time>2.1: screen="win"
	queue_redraw()
	effects.queue_redraw()
func defend():
	var difficulty=level if mode==0 else 3
	next_defence=elapsed+12-difficulty*.65
	var action=(moves+difficulty)%4
	if action==0:
		rage=max(0.,rage-6)
		reaction="Deep breaths...  -6"
	elif action==1 and difficulty>=4:
		away=2.5
		reaction="Gone for a cuppa!"
	elif action==2 and difficulty>=6:
		rage=max(0.,rage-9)
		reaction="Pranked YOU!  -9"
	else:
		reaction="Tidied up. As usual."
		if space.changed.has(1): reaction="Found the remote!"
		elif space.changed.has(0): reaction="Match back on!"
		space.changed.clear()
		used.clear()
		space.queue_redraw()
		rage=max(0.,rage-4)
func button(t,x,y,w,h,key,c=W,size=33):
	box(x,y,w,h,c,min(30,h*.38),6,7)
	if h>=80: line([x-w*.5+33,y-h*.5+12,x+w*.5-33,y-h*.5+12],"#ffffff69",5)
	label(t,x,y,size,K,0,0,0,w-22)
	buttons.append([Rect2(x-w*.5,y-h*.5,w,h),key])
func coin(x,y):
	oval(x,y,25,25,"#f59021",5)
	oval(x,y-3,21,21,Y)
	star(x,y-3,15,"#ec8420",5,.52,0)
func backdrop():
	sun.draw_rect(Rect2(-4000,-4000,9000,9000),Color("#ffb625"))
	var center=v(cx,cy)
	for i in 24:
		var a=v(4000,0).rotated(i*PI/12+.09)
		sun.draw_colored_polygon(PackedVector2Array([center,center+a,center+a.rotated(.126)]),Color("#ffce37"))
	for i in 25:
		for j in 12:
			for side in [-1,1]:
				var x=cx+side*(cx-i*20+j%2*10)
				if i+j<23:
					for y in [j*20,cy*2-j*20]: sun.draw_circle(v(x,y),(23-i-j)*.33,Color("#ee732258"))
func show_person(p,x,y,z,female,a,rot=0.):
	p.visible=true
	p.position=v(x,y+sin(clock*3)*4)
	p.scale=v(z,z)
	p.rotation=rot
	p.phase=clock
	p.girl=female
	p.profile=persona if screen in ["select","run","boom"] else -1
	p.mood=a
	p.outfit=int(data.skin)
	p.talking=screen=="run" and idle<.45 and moves>0
	p.queue_redraw()
func _draw():
	buttons.clear()
	partner.z_index=0
	partner.hide()
	second.hide()
	space.hide()
	if screen=="home":
		home()
	elif screen=="run" or screen=="boom":
		game()
	else:
		panel()
func home():
	box(101,56,155,60,K)
	coin(52,56)
	label(str(int(data.coins)),122,56,31,W)
	button("",cx*2-63,56,76,66,"sound")
	var x=cx*2-67
	poly([x-18,48,x-8,48,x+4,37,x+4,74,x-8,63,x-18,63],K,2)
	if data.sound: line([x+12,46,x+18,56,x+12,66],K,5)
	else: line([x-20,76,x+22,34],R,6)
	var y=232 if wide else 245
	var z=1.21 if wide else .90
	var gap=518 if wide else 181
	var py=488 if wide else 642
	show_person(partner,cx-gap,py,z,false,3,.14)
	show_person(second,cx+gap,py,z,true,4,-.15)
	for side in [-1,1]:
		x=cx+side*250
		poly([x,y-28,x+side*60,y-94,x+side*50,y-42,x+side*89,y-48,x+side*7,y+28,x+side*23,y-17],W,6)
		star(cx+side*203,y-109,19,W,4,.34)
	label("LAST",cx,y-34,158,W,24,14,-.06,490)
	label("NERVE",cx,y+100,164,R,24,14,-.06,643)
	var by=538 if wide else 1010
	button("",cx,by,395,116,"play",G)
	poly([cx-131,by-29,cx-131,by+29,cx-86,by],W,6)
	label("PLAY",cx+31,by,69,W,10,4)
	button("Handbook",cx-125,by+121,234,74,"book",W,30)
	button("Outfits",cx+125,by+121,234,74,"shop",W,30)
	label("BREAKGOD STUDIOS",cx,cy*2-47,23)
func panel():
	var y=cy-310
	box(cx,cy,676,756,"#fff2cd",42,7,9)
	button("<",cx-274,y,68,64,"back",Y)
	var titles={"modes":"Play","select":"Your partner","levels":"Campaign","pause":"Paused","win":"Meltdown!","secrets":"Weaknesses","book":"Handbook","shop":"Outfits"}
	label(titles[screen],cx-20 if screen in ["book","secrets"] else cx,y,49,R,7,3,0,334 if screen in ["book","secrets"] else 440)
	match screen:
		"modes":
			for i in 4: button(modes[i],cx,y+145+i*128,533,98,"mode"+str(i),[G,Y,B,"#ff8bb5"][i],40)
			label("Daily resets at midnight UTC",cx,y+641,24)
		"select":
			for i in 2:
				var x=cx-151+i*302
				button(" ",x,y+201,270,235,"sex"+str(i),G if bool(i)==data.girl else W)
				show_person(partner if !i else second,x,y+164,.308,i==1,0)
				label(["Boyfriend","Girlfriend"][i],x,y+294,28)
			var info=rules.personalities[persona]
			label(info[0],cx,y+412,35,K,0,0,0,440)
			label(info[1],cx,y+464,24,K,0,0,0,440)
			if mode in [1,2]:
				label("Personality   %d / %d"%[persona+1,rules.personalities.size()],cx,y+358,23)
				button("<",cx-266,y+427,66,75,"prev",B)
				button(">",cx+266,y+427,66,75,"next",B)
			else: label(rooms[location]+"  /  "+("Daily" if mode==3 else rules.levels[level][0]),cx,y+358,24)
			button("Start",cx,y+585,480,100,"start",G,48)
		"levels":
			for i in rules.levels.size():
				var x=cx-147+i%2*294
				var yy=y+111+int(i/2)*99
				var open=i<=data.stars.size()
				button(str(i+1)+". "+rules.levels[i][0] if open else str(i+1)+"   Locked",x,yy,276,78,"lv"+str(i) if open else "locked",G if open else "#e0ccbd",25)
				for j in int(data.stars.get(str(i),0)): star(x-26+j*26,yy+37,14)
		"pause":
			label("Tap sparkles or hold for tricks.",cx,y+109,27)
			label("Swipe empty space to switch rooms.",cx,y+160,26)
			label("Drag remote to cushion, biscuit to tea.",cx,y+210,25)
			button("Resume",cx,y+329,460,88,"resume",G)
			button("Restart",cx,y+449,460,88,"start",Y)
			button("Main menu",cx,y+569,460,88,"home")
		"win":
			for i in 3: star(cx+(i-1)*128,y+165,63,Y if stars>i else "#dbc7bf")
			label("%d moves   /   %.1f seconds"%[moves,elapsed],cx,y+273,31)
			label("+%d coins    Best: %.1fs"%[earned,data.record[record_key()]],cx,y+337,31)
			button("Next level" if mode==0 and level+1<rules.levels.size() else "Again",cx,y+467,495,102,"again",G,42)
			button("Main menu",cx,y+598,455,81,"home")
		"secrets":
			button("Combos",cx+233,y,142,61,"book",B,23)
			label("Discovered   %d / %d"%[data.secrets.size(),rules.personalities.size()],cx,y+75,25)
			for i in rules.personalities.size():
				var profile=rules.personalities[i]
				var pair=profile[4]
				var known=i in data.secrets
				var row=y+133+i*56
				star(cx-275,row,19,Y if known else "#dbc7bf")
				label(profile[0],cx-146,row,21,K,0,0,0,207)
				var clue=rules.actions[pair[0]][0]+" + "+(rules.actions[pair[1]][0] if known else "?")
				label(clue,cx+131,row,20,K,0,0,0,322)
		"book":
			button("Secrets",cx+233,y,142,61,"secrets",B,23)
			label("Combo medals   %d / %d"%[data.found.size(),rules.combos.size()],cx,y+79,29)
			for i in rules.combos.size():
				var combo=rules.combos[i]
				var found=i in data.found
				star(cx-260,y+146+i*78,30,Y if found else "#d6bfae")
				label(combo[0] if found else "???",cx+22,y+130+i*78,29)
				var hint=""
				for j in combo[1]: hint+=(" + " if hint else "")+(rules.actions[j][0] if found or !hint else "?")
				label(hint,cx+22,y+162+i*78,22,K,0,0,0,480)
		"shop":
			show_person(partner,cx,y+195,.53,data.girl,0)
			label("%d coins"%data.coins,cx,y+373,28)
			for i in 3:
				var owned=i in data.skins
				button(["Classic","Grape","Marmalade"][i]+("   /   On" if data.skin==i else "   /   Wear" if owned else "   /   60 coins"),cx,y+449+i*84,525,66,"wear"+str(i),G if data.skin==i else W,27)
func game():
	var x=1065 if wide else cx
	var y=105 if wide else 66
	space.visible=true
	space.position=v(25,6) if wide else v(0,223)
	space.room=location
	if away<=0:
		var p=space.position+v(360+sin(clock*31)*stage*.7,307)
		# Spring back from a prank, then settle into the idle pose.
		var kick=sin(idle*15)*exp(-idle*5) if moves else 0.
		var lean=(1 if moves%2 else -1)*kick*.22
		show_person(partner,p.x,p.y-abs(kick)*38,.51,data.girl,stage,lean+sin(clock*6)*.022*stage)
		partner.scale*=v(1-kick*.14,1+kick*.14)
	button("II",x+277,y,75,72,"pause")
	label(rooms[location],x-54,y,45,W,8,3)
	y+=94
	box(x,y,628,68,K)
	var fill=max(0.,rage*6.13)
	if fill>12: box(x-306+fill/2,y,fill,52,[G,Y,"#ff8d29",R,"#f02147"][stage],21,0)
	label(["Happy","Irritated","Frustrated","Furious","Explosive"][stage]+"   %d%%"%rage,x,y,33,W,6)
	y+=101 if wide else 910
	label("%s    /    %d moves    /    %.1fs"%[rules.personalities[persona][0],moves,elapsed],x,y,26)
	var objective="Reach 100% rage"
	if mode==0:
		var lv=rules.levels[level]
		if goal<lv[3].size(): objective=action_hint(lv[3][goal])
		objective+="   /   3 stars in %d"%lv[4]
	label(objective,x,y+49,29,K,0,0,0,678)
	if wide:
		box(x,y+205,604,166,W,28)
		label("Try this",x,y+168,29,R)
		label(tip,x,y+226,27,K,0,0,0,550)
	else:
		label(tip,x,y+99,24,K,0,0,0,665)
	var yy=696 if wide else 1230
	button("<",x-258,yy,88,68,"left")
	button(">",x+258,yy,88,68,"right")
	for i in rooms.size(): oval(x+(i-1.5)*42,yy,12,12,G if i==location else W,4)
func overlay():
	if screen not in ["run","boom"]: return
	var p=space.position+v(360,53)
	if screen=="boom":
		var u=result_time
		var x=cx
		var y=cy
		effects.draw_rect(Rect2(-3000,-3000,7000,7000),Color("381534cf"))
		for i in 22:
			var a=v(0,-1).rotated(i*TAU/22+u*2)
			effects.draw_line(v(x,y)+a*112,v(x,y)+a*(300+50*sin(i+u*9)),Color(Y if i%2 else R),24)
		var spin=level%2==0 if mode==0 else persona!=2
		partner.z_index=8
		partner.show()
		partner.position=v(x,y-55+sin(u*15)*(25 if spin else 117))
		partner.scale=Vector2.ONE*(1+.27*sin(u*12))
		partner.rotation=u*TAU*2 if spin else sin(u*17)*.42
		partner.mood=4
		return
	if location==3 and space.changed.has(26):
		for i in 24:
			var t=fmod(elapsed*.35+i*.173,1.)
			var point=p+v(sin(i*17.)*267+sin(6*t)*23,500-455*t)
			var radius=(8+i%5*4)*(1.-t*.7)
			effects.draw_circle(point,radius,Color("88edff80"))
			effects.draw_arc(point,radius,0,TAU,24,Color(W),2)
			effects.draw_circle(point-v(radius*.35,radius*.35),radius*.23,Color.WHITE)
	var rect=StyleBoxFlat.new()
	rect.bg_color=Color(W)
	rect.border_color=Color(K)
	rect.set_border_width_all(5)
	rect.set_corner_radius_all(24)
	effects.draw_colored_polygon(PackedVector2Array([p+v(-19,23),p+v(14,24),p+v(-14,58)]),Color(K))
	effects.draw_style_box(rect,Rect2(p-v(312,34),v(624,68)))
	var message=reaction
	if picked>=0 and pressed:
		var base=location*9+picked
		var extra=holds
		message=rules.actions[base][0]
		if base in extra: message+="   /   Hold: "+rules.actions[extra[base]][0]
	var size=29
	while font.get_string_size(message,0,-1,size).x>578: size-=1
	effects.draw_string(font,p+v(-300,size*.34),message,HORIZONTAL_ALIGNMENT_CENTER,600,size,Color(K))
func action_hint(id):
	var what=rules.actions[id][0]
	if id==1: what="Hold Remote"
	elif id==34: what="Drag duck to suds"
	elif id in holds.values(): what="Hold "+space.names[int(id/9)*7+holds.find_key(id)%9]
	return rooms[int(id/9)]+"  /  "+what
func start():
	screen="run"
	partner.z_index=0
	if mode==0: location=rules.levels[level][1]
	elif mode==3: location=day%rooms.size()
	else: location=0
	rage=0
	stage=0
	elapsed=0
	away=0
	idle=0
	moves=0
	goal=0
	next_defence=10
	secret_used=false
	history.clear()
	used.clear()
	space.changed.clear()
	space.queue_redraw()
	reaction="What a lovely quiet day."
	tip=["Tap TV, then drag remote to cushion","Make tea, then drag biscuit to cup","Tap duvet, then tap alarm","Add suds, then drag duck to suds"][location]
func record_key():
	return str(mode)+"-"+str(level if mode==0 else day if mode==3 else persona)
func prank(i,alt):
	if away>0:
		reaction="Back in a tick!"
		return
	var id=location*9+i
	if alt:
		id=holds.get(id,id)
	elif id==1:
		reaction="Hands off my remote!"
		tip="Drag remote onto cushion or hold it"
		return
	var action=rules.actions[id]
	var profile=rules.personalities[persona]
	var weak=id in profile[2]
	var gain=int((action[1]+(8 if weak else 0))/(1+used.get(id,0)*1.5))
	used[id]=used.get(id,0)+1
	history.append(id)
	space.changed[location*7+i]=true
	space.queue_redraw()
	moves+=1
	idle=0
	reaction=profile[3] if weak and moves%2==0 else action[2]
	if mode==0:
		var objectives=rules.levels[level][3]
		if goal<objectives.size() and id==objectives[goal]: goal+=1
	var combo_name=""
	for j in rules.combos.size():
		var combo=rules.combos[j]
		if history.slice(-combo[1].size())==combo[1]:
			gain+=rules.combo_bonus
			combo_name=combo[0]
			if j not in data.found:
				data.found.append(j)
				data.coins+=10
				save()
	var secret=!secret_used and history.slice(-2)==profile[4]
	if secret:
		secret_used=true
		gain+=rules.secret_bonus
		if persona not in data.secrets:
			data.secrets.append(persona)
			data.coins+=10
			save()
	tip=(combo_name if combo_name else action[0])+"   +%d rage"%gain
	if gain<9: tip+="   /   Mix it up!"
	if secret:
		reaction=profile[5]
		tip="Secret weakness!   +%d rage"%gain
	elif combo_name: reaction="COMBO!  "+combo_name
	elif stage>=3: reaction=profile[5]
	rage=min(100.,rage+gain)
	stage=clampi(ceili(rage/20)-1,0,4)
	if combo_name or secret: beep(390,.33,3.)
	elif id in [31,34]: beep(1250,.24,.32)
	elif id in [19,25]: beep(760,.45,.22)
	elif id in [22,26]: beep(110,.65,.3)
	elif id in [5,15]: beep(165,.38,3.4)
	else: beep(220+id*20,.21,.54)
	if rage>=100:
		if mode==0 and goal<rules.levels[level][3].size():
			rage=99
			tip="Finish the objective above!"
		else: finish()
func finish():
	stars=clampi(3-ceili((moves-(rules.levels[level][4] if mode==0 else 6))/2.),1,3)
	earned=stars*10
	data.coins+=earned
	if mode==0: data.stars[str(level)]=max(data.stars.get(str(level),0),stars)
	data.record[record_key()]=min(data.record.get(record_key(),elapsed),elapsed)
	save()
	screen="boom"
	result_time=0
	beep(135,1.1,5.)
func activate(key):
	beep(550)
	match key:
		"sound":
			data.sound=!data.sound
			save()
		"play": screen="modes"
		"back": screen={"levels":"modes","select":"levels" if mode==0 else "modes","pause":"run"}.get(screen,"home")
		"prev","next": persona=posmod(persona+(1 if key=="next" else -1),rules.personalities.size())
		"start": start()
		"again":
			if mode==0 and level+1<rules.levels.size():
				level+=1
				persona=rules.levels[level][2]
			start()
		"resume": screen="run"
		"left","right":
			location=posmod(location+(1 if key=="right" else -1),rooms.size())
			space.queue_redraw()
			tip=["Hold TV to spoil the score","Hold biscuit to dunk","Hold alarm for a flock","Lift the seat, then use the last roll"][location]
		"locked": pass
		_:
			var n=key.trim_prefix("lv").to_int() if key.begins_with("lv") else key.right(1).to_int()
			if key.begins_with("mode"):
				mode=n
				screen="levels" if !mode else "select"
				if mode==3:
					location=day%rooms.size()
					persona=int(day/rooms.size())%rules.personalities.size()
			elif key.begins_with("lv"):
				level=n
				location=rules.levels[n][1]
				persona=rules.levels[n][2]
				screen="select"
			elif key.begins_with("sex"):
				data.girl=bool(n)
				save()
			elif key.begins_with("wear"):
				if n not in data.skins and data.coins>=60:
					data.coins-=60
					data.skins.append(n)
				if n in data.skins: data.skin=n
				save()
			else: screen=key
func _input(event):
	if screen=="boom": return
	if event is InputEventMouseMotion and pressed and picked>=0:
		var p=to_local(event.position)
		if p.distance_to(down)>17:
			space.drag=picked
			space.cursor=p-space.position
			space.queue_redraw()
	if !(event is InputEventMouseButton) or event.button_index!=1: return
	var p=to_local(event.position)
	if event.pressed:
		down=p
		held=0
		pressed=true
		picked=space.hit(p-space.position) if screen=="run" else -1
		return
	if !pressed: return
	pressed=false
	space.drag=-1
	space.queue_redraw()
	for b in buttons:
		if b[0].has_point(p) and b[0].has_point(down):
			activate(b[1])
			return
	if screen!="run": return
	var target=space.hit(p-space.position)
	if picked>=0 and drops.get(location*9+picked,-2)==target:
		prank(picked,true)
	elif abs(p.x-down.x)>112: activate("left" if p.x>down.x else "right")
	elif picked>=0: prank(picked,held>.46)
