extends "res://ink.gd"
const rules=preload("res://rules.tres")
const SAVE="user://nerve.json"
const modes=["Campaign","Speed Rage","Sandbox","Daily Challenge","Don't Get Caught","Couples Chaos","Revenge","Date Night Disaster","One Last Nerve"]
const DATE=[6,10,16,5,20]
const PLANS={
	2:[7,0,1], 4:[10,16,11], 5:[18,24,19]
}
const TITLES=["Dust tornado!","Sent off!","Duvet escape!","Going live!","Leg day!","Lag spike!","Biscuit funeral!","Astral exit!","Out of line!","Wardrobe crisis!"]
var watch=preload("res://lookout.gd").new()
var plan=[]
var deadline=0.
var search_at=0.
var returning=false
var patrol_x=0.
var guard_slot=-1
var player=1
var first_score=0.
var first_moves=0
var first_caught=0
var verdict=""
var last_nerve=-1
var copied=false
var active_watch:
	get: return mode not in [2,8]

const rooms=["Living room","Kitchen","Bedroom","Bathroom","Supermarket","Restaurant","Airport","Holiday resort","Camping trip","Christmas dinner","Wedding day","Flat-pack shop"]
const CHAPTERS=["Home","Outings","Holiday","Seasons","Finale"]
const CHAPTER_ROOMS=[0,4,6,8,10]
const LEVEL_START=[0,12,16,20,24]
const MEDAL_START=[0,7,11,15,19]
var chapter=0
var packed=false
const DISTRACTIONS=["Ring bell","Ring bell","Ring bell","Ring bell","Call aisle 3","Call waiter","Gate call","Ice cream!","Owl call","Door knock","Group photo","Free samples"]
const SNEAK_STEPS={2:1,12:43,14:52,16:61,18:70,20:79,22:88,24:97,26:106}
var sandbox_start=0
const holds={0:7,2:8,11:16,12:17,19:25,22:26,31:34,33:35,37:43,40:44,46:52,48:53,55:61,57:62,64:70,66:71,73:79,75:80,82:88,84:89,91:97,93:98,100:106,102:107}
const drops={1:3,11:1,31:5,37:0,40:2,46:2,48:5,55:0,57:5,64:0,66:2,73:0,75:2,82:0,84:2,91:0,93:2,100:0,102:2}
var secret_used=false
var data={"tutorial":false,"music":true,"vibration":false,"motion":false,"effects":false,"secrets":[],"coins":0,"stars":{},"found":[],"skins":[0],"skin":0,"sound":true,"girl":false,"record":{}}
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
const Lesson=preload("res://lesson.gd")
const TITLE=preload("res://art/title.png")
var lesson
var audio=preload("res://sound.gd").new()
var coach=preload("res://coach.gd").new()
var feedback_age=10.
var feedback_pos=Vector2.ZERO
var points=0
var combo_active=false
var stalled=0.
var travel=0.
var screen_age=0.
var last_screen=""
var settings_from="home"
var dragged=false
var beginner:
	get: return !lesson and mode==0 and level<5
var effects=Node2D.new()

var sun=Node2D.new()
var testing=false
var stage=0
var result_time=0.
func restore(saved):
	if !(saved is Dictionary): return
	data.merge(saved,true)
	# Existing players can opt into practice. Respect an earlier mute choice.
	if !saved.has("tutorial"): data.tutorial=true
	if !saved.has("music"): data.music=data.sound
	for field in ["skins","found","secrets"]:
		data[field]=data[field].map(func(id): return int(id))

# Godot writes user:// asynchronously to IndexedDB in the Web export. Keep the
# last write synchronously on the same origin in case the tab closes first.
const JOURNAL="last-nerve/nerve.json"
func read_progress():
	var saved=null
	if FileAccess.file_exists(SAVE):
		saved=JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	if OS.has_feature("web"):
		var backup=JavaScriptBridge.eval("try { localStorage.getItem('%s') } catch(e) { null }"%JOURNAL)
		if backup is String:
			saved=newest(saved,JSON.parse_string(backup))
	restore(saved)

func newest(saved,recent):
	if recent is Dictionary and (!(saved is Dictionary) or recent.get("written",0)>saved.get("written",0)):
		return recent
	return saved

func _ready():
	Engine.max_fps=60
	if !testing: read_progress()
	coach.game=self
	coach.z_index=9
	sun.z_index=-2
	sun.draw.connect(backdrop)
	for node in [sun,space,partner,second,audio,effects,coach]: add_child(node)
	effects.z_index=6
	effects.draw.connect(overlay)
	day=int(Time.get_unix_time_from_system()/86400)
	if !testing and !data.tutorial: teach()

func teach():
	lesson=Lesson.new()
	mode=0
	level=0
	persona=0
	start()
	reaction="Just five minutes of peace, please."

func end_lesson():
	lesson=null
	data.tutorial=true
	save()
	screen="home"

func save():
	if testing: return
	data.written=Time.get_unix_time_from_system()
	var payload=JSON.stringify(data)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("try { localStorage.setItem('%s', %s) } catch(e) {}"%[JOURNAL,JSON.stringify(payload)])
	var file=FileAccess.open(SAVE,FileAccess.WRITE)
	if file:
		file.store_string(payload)
		file.close()
func beep(hz,duration=.13,end=1.7):
	if testing or !data.sound: return
	audio.chirp(hz,duration,end)
func _process(dt):
	clock+=dt
	if last_screen!=screen:
		last_screen=screen
		screen_age=0
		buttons.clear()
	screen_age+=dt
	if !testing: audio.update(data.music and screen in ["run","boom"],rage)
	coach.queue_redraw()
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
		stalled+=dt
		feedback_age+=dt
		if lesson: lesson.age+=dt
		space.animate(dt,data.motion,data.effects,picked if pressed else -1)
		var destination=sin(elapsed*1.45)*74
		if watch.window>1.5: destination=-120
		elif watch.incoming>0: destination=0.
		elif watch.guarded>=0 and int(guard_slot/9)==location:
			destination=clampf(space.pos(guard_slot%9).x-360,-115,115)
		patrol_x=move_toward(patrol_x,destination,dt*165)
		if active_watch and !lesson:
			tick_round(dt)
		stage=clampi(ceili(rage/20)-1,0,4)
	if screen=="boom":
		result_time+=dt
		if result_time>(.8 if data.motion else 2.1):
			screen="trained" if lesson else "win"
	queue_redraw()
	effects.queue_redraw()
func tick_round(dt):
	if watch.window>0 and watch.window<=1.5 and !returning:
		returning=true
		reaction="Hang on... what are you up to?"
		beep(480,.12,.65)
	if !beginner and mode!=6 and search_at>0 and elapsed>=search_at and watch.window==0 and watch.incoming==0:
		search_at=0
		if space.changed.has(1): reaction="Found the remote! My turn."
		elif space.changed.has(0): reaction="Match back on. Nice try!"
		else: reaction="All tidy again. Your move."
		space.changed.clear()
		space.queue_redraw()
		rage=max(0.,rage-5)
		history.clear()
	if !beginner and idle>5 and mode!=6: rage=max(0.,rage-dt*rules.decay)
	if deadline>0 and elapsed>deadline:
		deadline=0
		goal=0
		reaction="Too slow! I fixed it."
		history.clear()
		space.changed.clear()
		space.queue_redraw()
	match watch.tick(dt):
		"hit":
			guard_slot=watch.guarded
			if guard_slot in holds.values(): guard_slot=holds.find_key(guard_slot)
			rage=max(0.,rage-15)
			if deadline>0:
				deadline=0
				goal=0
			history.clear()
			space.changed.clear()
			space.queue_redraw()
			reaction="Pillow to the face!  -15"
			tip="Guarded: "+rules.actions[watch.last][0] if watch.last>=0 else "Dodge the next pillow!"
			beep(115,.38,.3)
			if mode==6: lose("You got pillow-smacked!")
		"attack":
			reaction="Incoming pillow!"
			beep(340,.25,2.)
	if mode==6 and screen=="run" and watch.dodges>=5: finish()

func lose(reason):
	verdict=reason
	screen="lost"

func tactic():
	if lesson and lesson.step not in [Lesson.BELL,Lesson.DODGE]: return
	match watch.distract():
		"dodge":
			reaction="Oi! Stand still!"
			tip="Dodged! Suspicion down."
			beep(490,.18,2.)
			if lesson: lesson.advance()
		"bell":
			returning=false
			reaction={4:"Free samples? Where?!",5:"We didn’t order that!",6:"Is that our flight?!",7:"Two scoops, please!",8:"Was that an owl or your dad?",9:"More cousins? Where will they sit?",10:"Everyone say cheese!",11:"Are those free meatballs?"}.get(location,"Who’s at the door?")
			tip="Two safe pranks before they return!"
			beep(720,.48,.75)
			if lesson: lesson.advance()
		_: tip="Distraction recharging. Wait for green."

func caught_in_act(id):
	if !active_watch or mode==6 or (lesson and lesson.step not in [Lesson.NOISE,Lesson.TEA]): return false
	var base=holds.find_key(id) if id in holds.values() else id
	var off_side=abs(patrol_x)>50 and (space.pos(base%9).x-360)*patrol_x<0
	if beginner: watch.alert=minf(watch.alert,20.+level*6.)
	var status=watch.attempt(id,used.get(id,0),off_side)
	if beginner and status=="seen": watch.alert*=.42+level*.07
	match status:
		"incoming": reaction="Dodge the pillow!"
		"guarded":
			reaction="I'm guarding that! Distract me first."
			tip=DISTRACTIONS[location]+" clears the guard."
		"caught":
			tip="Dodge or lose 15 rage!"
			reaction="CAUGHT! Pillow incoming!"
			moves+=1
			history.clear()
			beep(180,.46,2.)
			if lesson: lesson.advance()
			if mode==4: lose("Spotted after %d tricks!"%used.size())
		_: return false
	return true

func button(t,x,y,w,h,key,c=W,size=33):
	var rect=Rect2(x-w*.5,y-h*.5,w,h)
	if pressed and rect.has_point(down): y+=5
	box(x,y,w,h,c,min(30,h*.38),6,7)
	if h<=112:
		line([x-w*.31,y+h*.5-10,x+w*.31,y+h*.5-10],"#42153425",7)
	if h>=80: line([x-w*.5+33,y-h*.5+12,x+w*.5-33,y-h*.5+12],"#ffffff69",5)
	label(t,x,y,size,K,0,0,0,w-22)
	buttons.append([rect,key])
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
	p.position=v(x,y+(0 if data.motion else sin(clock*3)*4))
	p.scale=v(z,z)
	p.rotation=rot
	p.phase=1. if data.motion else clock
	p.laugh=screen=="run" and watch.guarded>=0 and stage<3
	p.girl=female
	p.walking=screen=="run"
	p.stride=sin(elapsed*9) if !data.motion and watch.window<=0 and watch.incoming<=0 else 0.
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
	draw_rect(Rect2(-4000,-4000,9000,9000),Color("350725"))
	var drift=0 if data.motion else 4*sin(clock*1.6)
	var padding=clampf((get_viewport_rect().size.y/scale.y-1280)*.5,0,160) if !wide else 0.
	var w=546 if wide else 730
	var left=80 if wide else cx-w*.5
	draw_texture_rect(TITLE,Rect2(left,-6+drift-padding,w,w*1.5+padding*.53),false)
	if !data.effects:
		# Steam curls rise from the illustrated ears and fade before the logo.
		if !data.motion:
			for i in 4:
				var u=fmod(clock*.85+i*.25,1.)
				var centre=v(left+w*(.13-.05*u),drift-padding+w*(.47-.112*u)+padding*.16)
				var radius=w*(.009+.019*u)
				oval(centre.x,centre.y,radius,radius,Color(1,.94,.89,.85*(1-u)))
		for i in 7:
			var x=left+w*(.10+.133*i)
			var y=w*(.35+.13*sin(i*4))-padding*.85
			var shine=1. if data.motion else max(0.,sin(clock*2+i))
			if shine>.25: star(x,y,18*shine,W,4,.24,1)
	var x=1020 if wide else cx
	var by=347 if wide else 940
	box(x,by+82,653,407,"#350725",68,0)
	if padding>75:
		label("BREAKGOD STUDIOS",x,by-116,24,W)
		for side in [-1,1]: star(x+side*183,by-116,16,Y,4,.44,0)
	button("",x,by,495,116,"play",Y)
	poly([x-148,by-28,x-148,by+28,x-100,by],W,6)
	label("PLAY",x+28,by,71,K)
	button("Tutorial",x-202,by+126,190,84,"tutorial",B,29)
	button("Handbook",x,by+126,195,84,"book",W,28)
	button("Outfits",x+202,by+126,190,84,"shop","#ffa9cb",29)
	button("Settings",x+84,by+231,259,76,"settings",W,28)
	coin(x-173,by+231)
	label(str(int(data.coins)),x-100,by+231,30,Y,0,0,0,82)
	if padding<=75: label("BREAKGOD STUDIOS",x,by+300,22,"#f6c9dc")
func panel():
	var y=cy-310
	box(cx,cy,684,774,K,45,7,9)
	box(cx,cy+54,670,655,"#fff3dc",37,0)
	button("<",cx-274,y,68,64,"back",Y)
	var titles={"settings":"Settings","trained":"You did it!","modes":"Pick a mode","select":"Your partner","levels":"Campaign","pause":"Paused","lost":"Busted!","pass":"Swap turns","win":"Results","secrets":"Weaknesses","book":"Handbook","shop":"Outfits"}
	label(titles[screen],cx-20 if screen in ["book","secrets"] else cx-32 if screen=="levels" else cx,y,46,W,4,2,0,310 if screen in ["book","secrets","levels"] else 440)
	match screen:
		"settings":
			var labels=["Music","Sound effects","Vibration","Reduced motion","Reduced effects"]
			var keys=["music","sound","vibration","motion","effects"]
			for i in keys.size():
				var on=data[keys[i]]
				var row=y+125+i*108
				button("",cx,row,586,88,keys[i],G if on else W)
				label(labels[i],cx-80,row,31,K,0,0,0,373)
				box(cx+191,row,141,54,K,25,0)
				label("ON" if on else "OFF",cx+191,row,26,W)
			label("Vibration depends on your device.",cx,y+642,24)
		"trained":
			for i in 3: star(cx+(i-1)*129,y+154,57,Y)
			label("100% rage!",cx,y+268,59,R,7,3)
			label("You survived the flying pillow.",cx,y+350,29)
			button("Campaign",cx,y+466,503,103,"graduate",G,42)
			button("Main menu",cx,y+596,393,80,"home")
		"modes":
			for i in modes.size():
				var col=cx if i==0 else cx-148+(i-1)%2*296
				var row=y+113 if i==0 else y+220+int((i-1)/2)*108
				button(modes[i],col,row,570 if !i else 275,83,"mode"+str(i),[G,Y,B,"#ff8bb5",W][i%5],36 if !i else 29)
			label("Daily resets at midnight UTC",cx,y+641,24)
		"select":
			for i in 2:
				var x=cx-151+i*302
				button(" ",x,y+201,270,235,"sex"+str(i),G if bool(i)==data.girl else W)
				show_person(partner if !i else second,x,y+164,.308,i==1,0)
				label(["Boyfriend","Girlfriend"][i],x,y+294,28)
			var info=rules.personalities[persona]
			label(info[0],cx,y+412,35,K,0,0,0,440)
			label(info[1],cx,y+457,24,K,0,0,0,440)
			var instructions=["Ring the bell for two safe pranks","Race to 100% rage","Explore freely without suspicion","A fresh pairing every day","Five different pranks. Never get spotted!","Pass the phone. Fastest to 100% wins!","Dodge five pillows. One hit ends it!","Chain five tricks before time runs out","Find the final prank in three guesses"]
			var preview=instructions[mode]
			if mode==0:
				var steps=PLANS.get(level,rules.levels[level][3])
				preview="Start with "+action_hint(steps[0]).split("  /  ")[-1] if steps else "Tap objects to fill the rage bar"
			label(preview,cx,y+508,25,K,0,0,0,595)
			if mode not in [0,3]:
				label("Personality   %d / %d"%[persona+1,rules.personalities.size()],cx,y+358,23)
				button("<",cx-266,y+427,66,75,"prev",B)
				button(">",cx+266,y+427,66,75,"next",B)
			else: label(rooms[location]+"  /  "+("Daily" if mode==3 else rules.levels[level][0]),cx,y+358,24)
			button("Start",cx,y+585,480,100,"start",G,48)
		"levels":
			button(CHAPTERS[(chapter+1)%CHAPTERS.size()]+" >",cx+224,y,188,73,"places",B,23)
			var start_index=LEVEL_START[chapter]
			for i in range(start_index,LEVEL_START[chapter+1] if chapter+1<LEVEL_START.size() else rules.levels.size()):
				var x=cx-147+i%2*294
				var yy=y+111+int((i-start_index)/2)*99
				var open=i<=data.stars.size()
				var key="lv"+str(i) if open else "locked"
				button("",x,yy,281,82,key,G if open else "#e6d7c8",25)
				space.illustrate(self,rules.levels[i][1],Rect2(x-126,yy-26,53,52))
				label(str(i+1)+". "+rules.levels[i][0],x+31,yy-10,22,K,0,0,0,191)
				label("Play" if open else "Locked",x+31,yy+14,17,K)
				for j in int(data.stars.get(str(i),0)): star(x-26+j*26,yy+37,14)
			if chapter>0:
				var first=CHAPTER_ROOMS[chapter]
				label(rooms[first]+"   /   "+rooms[first+1],cx,y+342,31,K,0,0,0,580)
				label("Finish level %d to unlock %s."%[start_index,CHAPTERS[chapter]] if data.stars.size()<start_index else "Complete the timed prank chains!",cx,y+405,25)
				button("Try in Sandbox",cx,y+545,444,88,"outing_demo",G)
		"lost","pass":
			if screen=="lost":
				star(cx,y+135,70,R,10,.71)
				label("!",cx,y+135,83,W,6)
			label(verdict,cx,y+224,34,K,0,0,0,560)
			label("Pass to player 2" if screen=="pass" else {4:"Use the bell before noisy pranks",6:"Tap DODGE as the pillow flies"}.get(mode,"Use the dialogue clue"),cx,y+294,28)
			button("Player 2 ready" if screen=="pass" else "Try again",cx,y+407,480,98,"second" if screen=="pass" else "start",G)
			button("Main menu",cx,y+555,460,80,"home")
		"pause":
			label("Tap, hold or drag. Swipe rooms.",cx,y+109,27)
			label("Quiet side reduces silent prank risk.",cx,y+160,26)
			button("Settings",cx,y+216,365,73,"settings",B)
			button("Resume",cx,y+329,460,88,"resume",G)
			button("Restart",cx,y+449,460,88,"start",Y)
			button("Main menu",cx,y+569,460,88,"home")
		"win":
			for i in 3:
				var pop=1. if data.motion else clampf((screen_age-i*.16)*6,.05,1.)
				star(cx+(i-1)*128,y+135,53*pop,Y if stars>i else "#dbc7bf")
			if !data.effects and !data.motion and screen_age<2:
				for i in 26:
					var dx=(i*137)%602-301
					var dy=fmod(i*71+screen_age*225,561.)
					line([cx+dx,y+80+dy,cx+dx+6,y+87+dy],[R,B,Y,G][i%4],5)
			label(verdict,cx,y+218,31,R,0,0,0,596)
			label("%d moves  /  %d caught  /  %.1fs"%[moves,watch.caught,elapsed],cx,y+271,28)
			label("+%d coins    Best: %.1fs"%[earned,data.record[record_key()]],cx,y+337,31)
			button("Next level" if mode==0 and level+1<rules.levels.size() else "Again",cx,y+467,495,102,"again",G,42)
			button("Main menu",cx-134,y+598,245,81,"home")
			button("Copied!" if copied else "Copy score",cx+134,y+598,245,81,"share",B)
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
			label("Medals   %d / %d"%[data.found.size(),rules.combos.size()],cx-111,y+79,26)
			button(CHAPTERS[(chapter+1)%CHAPTERS.size()],cx+190,y+79,169,54,"places",Y,22)
			var start_index=MEDAL_START[chapter]
			for i in range(start_index,MEDAL_START[chapter+1] if chapter+1<MEDAL_START.size() else rules.combos.size()):
				var combo=rules.combos[i]
				var found=i in data.found
				star(cx-260,y+146+(i-start_index)*78,30,Y if found else "#d6bfae")
				label(combo[0] if found else "???",cx+22,y+130+(i-start_index)*78,29)
				var hint=""
				for j in combo[1]: hint+=(" + " if hint else "")+(rules.actions[j][0] if found or !hint else "?")
				label(hint,cx+22,y+162+(i-start_index)*78,22,K,0,0,0,480)
		"shop":
			show_person(partner,cx,y+195,.53,data.girl,0)
			label("%d coins"%data.coins,cx,y+373,28)
			for i in 3:
				var owned=i in data.skins
				button(["Classic","Grape","Marmalade"][i]+("   /   On" if data.skin==i else "   /   Wear" if owned else "   /   60 coins"),cx,y+449+i*84,525,66,"wear"+str(i),G if data.skin==i else W,27)
func game():
	var x=1065 if wide else cx
	var y=105 if wide else 60
	draw_rect(Rect2(-3000,-3000,7000,7000),Color(K))
	space.visible=true
	space.position=v(25,6) if wide else v(0,223)
	space.room=location
	space.packed=packed
	if screen=="run" or screen=="boom":
		var stride=sin(elapsed*9)
		var patrol=0. if data.motion and lesson else clamp(patrol_x,-38,38) if lesson else patrol_x
		var sway=0 if data.motion else sin(clock*31)*stage*.7
		var base_y={1:375,5:363,9:342,10:342}.get(location,268)
		var p=space.position+v(360+patrol+sway,base_y if data.motion else base_y-abs(stride)*8)
		# Spring back from a prank, then settle into the idle pose.
		var kick=sin(idle*15)*exp(-idle*5) if moves and !data.motion else 0.
		var lean=(1 if moves%2 else -1)*kick*.22
		show_person(partner,p.x,p.y-abs(kick)*38,.53,data.girl,stage,0 if data.motion else lean+sin(clock*6)*.022*stage)
		partner.scale*=v(1-kick*.14,1+kick*.14)
		partner.gaze=clampf(patrol_x/48,-1,1)
		if watch.incoming>0: partner.mood=maxi(stage,3)
	if screen=="boom": return
	if lesson:
		button("Skip",x+251,y,141,75,"skip",W,27)
		button("II",x-272,y,87,75,"lesson_settings",B,29)
		label("Tutorial   %d / %d"%[lesson.step+1,Lesson.DONE],x-23,y,33,W)
	else:
		button("II",x+277,y,88,79,"pause")
		label(rooms[location],x-54,y,42,W,0,0,0,515)
	y+=97
	rage_meter(x,y)
	if lesson and lesson.step==Lesson.METER:
		buttons.append([Rect2(x-340,y-60,680,120),"meter"])
	y+=101 if wide else 910
	var info="%s  /  %d moves  /  %.1fs"%[rules.personalities[persona][0],moves,elapsed]
	var objective="Reach 100% rage"
	if mode==0: objective+="   /   Level %d"%(level+1)
	if goal<plan.size():
		objective="%d/%d  "%[goal+1,plan.size()]+action_hint(plan[goal])
		if mode==0 and SNEAK_STEPS.get(level)==plan[goal] and watch.window==0:
				objective=DISTRACTIONS[int(plan[goal]/9)]+" for cover"
		if deadline>0: objective+="  %.1fs"%max(0.,deadline-elapsed)
	if mode==4: objective="%d / 5 distinct tricks without getting caught"%used.size()
	if mode==5: objective="Player %d    /    %.1fs    /    Race to 100%%"%[player,elapsed]
	if mode==6: objective="%d / 5 dodged"%watch.dodges+("   /   Tap DODGE now!" if watch.incoming>0 else "   /   Next throw %.1fs"%watch.volley)
	if mode==8: objective="%d guesses left   /   "%(3-moves)+rooms[int(last_nerve/9)]
	if mode==1: objective="%.1fs    /    Race to 100%%"%elapsed
	if lesson:
		objective=Lesson.PROMPTS[lesson.step]
		tip=lesson.error if lesson.error else Lesson.EXPLAIN[lesson.step]
	elif stalled>=15 or (beginner and idle>2): tip=hint()
	if active_watch and (!lesson or lesson.step>=Lesson.BELL):
		var alert=watch.alert
		var status="Suspicion"
		var colour=Y if alert>=49 else G
		if !lesson and abs(patrol_x)>50 and watch.guarded<0 and !watch.revenge and watch.window<=0 and watch.incoming<=0:
			status="Quiet left" if patrol_x>0 else "Quiet right"
		if watch.window>0:
			status="Away  %.1fs  /  %d safe"%[watch.window,watch.cover]
			alert=watch.window*20
		elif watch.incoming>0:
			colour=R
			alert=watch.incoming*50
			status="PILLOW!   %.1fs"%watch.incoming
		elif mode==6: status="Get ready..."
		else: status+="   %d%%"%alert
		if lesson:
			if watch.incoming>0: status="PILLOW!"
			elif lesson.step==Lesson.RETURN:
				status="Suspicion   0%"
				alert=0
			elif watch.window>0: status="Distracted!"
		box(x,y,628,54,"#603553",23,0)
		if alert>3: box(x-305+alert*3.05,y,alert*6.1,42,colour,17,0)
		label(status,x,y,28,W,5)
	elif lesson:
		for i in Lesson.DONE: oval(x+(i-(Lesson.DONE-1)*.5)*38,y,10,10,Y if i<=lesson.step else "#805373")
	else: label(info,x,y,26,W,0,0,0,630)
	label(objective,x,y+53,33,Y,0,0,0,661)
	if wide:
		box(x,y+205,604,166,W,28)
		label(info,x,y+168,26,R,0,0,0,545)
		label(tip,x,y+226,27,K,0,0,0,550)
	else:
		label(tip,x,y+99,26,W,0,0,0,665)
	var yy=696 if wide else 1230
	if lesson:
		match lesson.step:
			Lesson.INTRO,Lesson.COMBO,Lesson.RETURN:
				button("Let’s prank!" if lesson.step==Lesson.INTRO else "Got it!",x,yy,415,83,"continue",G)
			Lesson.BELL,Lesson.DODGE:
				button("Ring bell" if lesson.step==Lesson.BELL else "DODGE!",x,yy,405,84,"tactic",G if lesson.step==Lesson.BELL else R)
			Lesson.SWIPE: button("Kitchen >",x,yy,350,78,"right",B)
			_: label("Follow the hand",x,yy,27,B)
		return
	button("<",x-258,yy,96,81,"left")
	button(">",x+258,yy,96,81,"right")
	if active_watch:
		var text=DISTRACTIONS[location]
		var colour=G
		if watch.incoming>0:
			text="DODGE!"
			colour=R
		elif mode==6: text="Wait for it..."
		elif watch.cooldown>0:
			text="Ready in %.1fs"%watch.cooldown
			colour=W
		button(text,x,yy,343,74,"tactic",colour)
	else:
		for i in rooms.size(): oval(x+(i-(rooms.size()-1)*.5)*32,yy,10,10,G if i==location else W,3)
func rage_meter(x,y):
	box(x+18,y,581,77,"#683e60",36,0)
	var fill=rage*5.66
	var colour=[G,Y,"#ff9337","#ff6548",R][stage]
	if fill>9: box(x-265+fill/2,y,fill,62,colour,31,0)
	label("RAGE   %d%%  /  100%%"%rage,x+31,y,32,W,6)
	x-=277
	oval(x,y,54,54,colour,6,0,W)
	for side in [-1,1]:
		oval(x+side*18,y-5,12,15,W,3)
		oval(x+side*15,y-5,5,8,K)
		line([x+side*6,y-23+stage*4,x+side*32,y-17-stage*3],K,7)
	if stage<3: line([x-18,y+17,x,y+26-stage*7,x+18,y+17],K,5)
	else: oval(x,y+25,21,5+stage*2,K)

func overlay():
	if !data.motion and screen_age<.16:
		effects.draw_rect(Rect2(-3000,-3000,7000,7000),Color(.12,.04,.13,.46*(1.-screen_age/.16)))
	if screen not in ["run","boom"]: return
	var p=space.position+v(360,53)
	if screen=="boom":
		var u=.1 if data.motion else result_time
		var x=cx
		var y=cy
		effects.draw_rect(Rect2(-3000,-3000,7000,7000),Color("381534cf"))
		for i in (0 if data.effects else 22):
			var a=v(0,-1).rotated(i*TAU/22+u*2)
			effects.draw_line(v(x,y)+a*112,v(x,y)+a*(300+50*sin(i+u*9)),Color(Y if i%2 else R),24)
		var spin=persona in [0,3,7,9]
		partner.z_index=8
		partner.show()
		partner.position=v(x,y-55+sin(u*15)*(25 if spin else 117))
		partner.scale=Vector2.ONE*(1+.27*sin(u*12))
		partner.rotation=u*TAU*2 if spin else sin(u*17)*.42
		match persona:
			1:
				partner.rotation=sin(u*9)*.22
				effects.draw_rect(Rect2(x+136,y-245+sin(u*12)*30,92,142),Color(R))
			2: partner.position.x+=sin(u*6)*147
			3:
				partner.rotation=sin(u*7)*.42
				partner.position.x+=sin(u*5)*115
			4: partner.scale.x*=1+abs(sin(u*12))*.55
			5:
				partner.position.x+=floor(sin(u*22)*3)*38
				partner.rotation=0
			6: partner.position.y=y-100+u*70
			7: partner.position.y-=u*u*80
			8: partner.rotation=round(sin(u*9)*2)*PI/4
			9: partner.outfit=int(u*9)%3
		if data.motion:
			partner.rotation=0
			partner.scale=Vector2.ONE
			partner.position=v(x,y-55)
		partner.mood=4
		return
	if watch.guarded>=0 and int(guard_slot/9)==location:
		var mark=space.position+space.pos(guard_slot%9)
		effects.draw_arc(mark,66,0,TAU*watch.guard_time/5,48,Color(R),10,true)
		effects.draw_line(mark-v(45,45),mark+v(45,45),Color(R),10,true)
	if watch.incoming>0:
		var center=p+v(0,404) if data.motion or lesson else p+v(120*sin(watch.incoming*4),260+(2-watch.incoming)*150)
		var size=98 if data.motion or lesson else 145-52*watch.incoming
		var pillow=PackedVector2Array()
		for corner in [v(-1,-.72),v(-.68,-.58),v(0,-.71),v(.68,-.58),v(1,-.72),v(.86,-.4),v(.94,0),v(.86,.4),v(1,.72),v(.68,.58),v(0,.71),v(-.68,.58),v(-1,.72),v(-.86,.4),v(-.94,0),v(-.86,-.4)]:
			pillow.append(center+corner.rotated((0 if data.motion else watch.incoming*5))*size)
		effects.draw_colored_polygon(pillow,Color("#a68aff"))
		pillow.append(pillow[0])
		effects.draw_polyline(pillow,Color(K),8,true)
		for j in range(0,16,2):
			effects.draw_line(pillow[j].lerp(center,.18),pillow[j+1].lerp(center,.18),Color(W),3,true)
		var patch=PackedVector2Array()
		for j in 10:
			patch.append(center+v(0,-size*(.34 if j%2==0 else .16)).rotated((0 if data.motion else watch.incoming*5)+j*PI/5))
		effects.draw_colored_polygon(patch,Color(Y))
	if !data.effects and !data.motion:
		ambience(p)
	if !data.effects and !data.motion and location==8:
		for j in 15:
			var spark=p+v(-15+sin(j*7+elapsed*2)*48,540-fmod(elapsed*65+j*37,115.))
			effects.draw_circle(spark,2+j%3,Color(Y))
	if !data.effects and !data.motion and !history.is_empty() and idle<1.6 and ((location==9 and history.back()==85) or (location==10 and history.back()==96)):
		for j in 38:
			var piece=p+v(200+sin(j*5)*idle*320,525-(350+j*11)*idle+450*idle*idle)
			effects.draw_line(piece,piece+v(9*cos(j),12*sin(j)),Color([B,Y,R,G][j%4]),7)
	if !data.effects and !data.motion and location==3 and space.changed.has(26):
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
	if picked>=0 and pressed and !lesson:
		var base=location*9+picked
		var extra=holds
		message=rules.actions[base][0]
		if base==1: message="Drag onto the star cushion"
		elif base in extra: message+="   /   Hold: "+rules.actions[extra[base]][0]
	var size=29
	while font.get_string_size(message,0,-1,size).x>578: size-=1
	effects.draw_string(font,p+v(-300,size*.34),message,HORIZONTAL_ALIGNMENT_CENTER,600,size,Color(K))
func ambience(p):
	match location:
		0,1,2,5,6,7,10,11:
			for j in 7:
				var pos=p+v(sin(j*8+clock*.4)*310,125+fmod(37*j+clock*15,230.))
				effects.draw_circle(pos,2+j%3,Color(1.,.94,.62,.3+.25*sin(j+clock*2)))
		9:
			for j in 13:
				var pos=p+v(198+j*37%125,42+fmod(j*33+clock*32,174.))
				effects.draw_circle(pos,3,Color("#ffffffcb"))
		4:
			var scanner=p+v(195,512+sin(clock*3)*29)
			effects.draw_line(scanner-v(49,0),scanner+v(49,0),Color("#ff5b5891"),3)

func action_hint(id):
	var what=rules.actions[id][0]
	if id==0: what="Tap TV"
	elif id==1: what="Drag remote to cushion"
	elif id==16: what="Drag biscuit to tea"
	elif id==34: what="Drag duck to suds"
	elif id==43: what="Drag cereal to trolley"
	elif id==44: what="Drag banana to scanner"
	elif id==52: what="Drag chips to burger"
	elif id==53: what="Drag phone to cake"
	elif id==61: what="Drag gnome to suitcase"
	elif id==62: what="Drag pillow to seat"
	elif id==70: what="Drag towel to sunbed"
	elif id==71: what="Drag parasol to juice"
	elif id==79: what="Drag boots to tent"
	elif id==80: what="Drag marshmallow to fire"
	elif id==88: what="Drag gravy to pudding"
	elif id==89: what="Drag sprout to gift"
	elif id==74: what="Tap campfire"
	elif id==97: what="Drag Keith to cake"
	elif id==98: what="Drag mic to speaker"
	elif id==106: what="Drag manual to sofa"
	elif id==107: what="Drag screws to shelf"
	elif id in holds.values(): what="Hold "+space.names[int(id/9)*7+holds.find_key(id)%9]
	else: what="Tap "+space.names[int(id/9)*7+id%9]
	return rooms[int(id/9)]+"  /  "+what
func start(second_turn=false):
	cancel_press()
	stalled=0.
	feedback_age=10.
	watch=preload("res://lookout.gd").new()
	watch.revenge=mode==6
	plan=[]
	packed=false
	deadline=0.
	copied=false
	player=2 if second_turn else 1
	verdict=""
	screen="run"
	partner.z_index=0
	if mode==0: location=rules.levels[level][1]
	elif mode==3: location=day%rooms.size()
	elif mode==2: location=sandbox_start
	else: location=0
	rage=0
	stage=0
	elapsed=0
	idle=0
	moves=0
	goal=0
	if mode==0: plan=PLANS.get(level,rules.levels[level][3])
	if mode==7: plan=DATE
	if mode==8:
		rage=99
		stage=4
		last_nerve=rules.personalities[persona][2].pick_random()
		location=int(last_nerve/9)
	search_at=0.
	patrol_x=0.
	guard_slot=-1
	returning=false
	secret_used=false
	history.clear()
	used.clear()
	space.changed.clear()
	space.bumps.clear()
	space.queue_redraw()
	reaction="What a lovely quiet day."
	tip=["Tap TV, then drag remote to cushion","Make tea, then drag biscuit to cup","Tap duvet, then tap alarm","Add suds, then drag duck to suds","Bin list, then drag cereal to trolley","Tap menu, then drag chips to burger","Tap case, then drag gnome to it","Tap sunbed, then drag towel to it","Tap tent, then drag boots to it","Tap pudding, then drag gravy to it","Tap cake, then drag Keith onto it","Tap sofa, then drag manual onto it"][location]
	if mode==8:
		reaction=rules.personalities[persona][1]
		tip="Clue: "+rules.actions[last_nerve][2]
	if active_watch and !plan: tip="Amber? Ring the bell. Red? Dodge!"
	if mode==6: tip="Tap DODGE when the pillow appears!"
	if plan.size()>0: tip="Follow the steps above. "+DISTRACTIONS[location]+" for cover."
func record_key():
	return str(mode)+"-"+str(level if mode==0 else day if mode==3 else persona)
func prank(i,alt):
	if mode==6 or screen!="run": return
	if lesson and !lesson.accept(holds.get(location*9+i,location*9+i) if alt else location*9+i,dragged): return
	var id=location*9+i
	if alt:
		id=holds.get(id,id)
	elif id==1:
		reaction="Hands off my remote!"
		tip="Drag remote onto cushion or hold it"
		return
	if mode==8:
		moves+=1
		if id==last_nerve:
			rage=100
			finish()
		elif moves>=3: lose("It was: "+rules.actions[last_nerve][0])
		else:
			reaction="Nope! Try again."
			tip=action_hint(last_nerve) if moves==2 else "Clue: "+rules.actions[last_nerve][2]
		return
	if mode==0 and goal<plan.size() and plan[goal]==id and SNEAK_STEPS.get(level)==id and watch.window==0:
		reaction="I’m watching you!"
		tip=DISTRACTIONS[location]+" first, then "+rules.actions[id][0].to_lower()
		return
	if caught_in_act(id): return
	if search_at==0: search_at=elapsed+maxf(7.,14.-stage*1.5)
	var action=rules.actions[id]
	var profile=rules.personalities[persona]
	var weak=id in profile[2]
	var gain=int((action[1]+(8 if weak else 0))/(1+used.get(id,0)*1.5))
	used[id]=used.get(id,0)+1
	history.append(id)
	if id==61: packed=true
	space.changed[location*7+i]=id
	space.queue_redraw()
	moves+=1
	idle=0
	reaction=profile[3] if weak and moves%2==0 else action[2]
	if goal<plan.size() and id==plan[goal]:
		goal+=1
		if mode==7 or (mode==0 and (level in PLANS or level>=12)):
			deadline=elapsed+10 if goal<plan.size() else 0.
	elif deadline>0:
		goal=0
		deadline=0
		reaction="Wrong order! Start the chain again."
	var combo_name=""
	for j in rules.combos.size():
		var combo=rules.combos[j]
		if history.slice(-combo[1].size())==combo[1]:
			gain+=rules.combo_bonus
			combo_name=combo[0]
			if !lesson and j not in data.found:
				data.found.append(j)
				data.coins+=10
				save()
	var secret=!secret_used and history.slice(-2)==profile[4]
	if secret:
		secret_used=true
		gain+=rules.secret_bonus
		if !lesson and persona not in data.secrets:
			data.secrets.append(persona)
			data.coins+=10
			save()
	if beginner: gain+=5-level
	tip=(combo_name if combo_name else action[0])+"   +%d rage"%gain
	if mode==0 and level==19 and goal==2: tip="Keith is packed! Swipe left to the resort."
	if used[id]>1: tip="Repeat prank • less rage. Try a fresh object."
	if goal>=plan.size() or (goal>0 and id==plan[goal-1]): stalled=0
	if secret:
		reaction=profile[5]
		tip="Secret weakness!   +%d rage"%gain
	elif combo_name: reaction="COMBO!  "+combo_name
	elif stage>=3: reaction=profile[5]
	feedback_age=0
	feedback_pos=space.pos(drops.get(location*9+i,i) if alt else i)
	points=gain
	combo_active=combo_name!=""
	space.impact(i,drops.get(location*9+i,i) if alt else i)
	if !testing:
		if data.vibration: Input.vibrate_handheld(65 if combo_active else 22)
		if data.sound: audio.react(min(4,int((rage+gain)/20)),data.girl)
	if lesson:
		lesson.advance()
		match lesson.step:
			Lesson.METER: watch.alert=25
			Lesson.COMBO: watch.alert=53
			Lesson.SWIPE: watch.alert=92
	rage=min(100.,rage+gain)
	stage=clampi(ceili(rage/20)-1,0,4)
	if combo_name or secret or id in [0,2,8,11,12,14,15,17,33,38,39,41,46,49,55,69,75,84,87,92,102,107]:
		if !testing and data.sound: audio.prank(id,combo_active or secret)
	elif id==44: beep(1030,.15,1.04)
	elif id in [31,34,67,68]: beep(1250,.24,.32)
	elif id in [19,25]: beep(760,.45,.22)
	elif id in [22,26]: beep(110,.65,.3)
	elif id in [85,96,105]: beep(1550,.16,.04)
	elif id in [5,76,98]: beep(165,.38,3.4)
	else: beep(220+id*20,.21,.54)
	if mode==4:
		if used.size()>=5: finish()
		else: rage=min(99.,rage)
	elif rage>=100:
		if goal<plan.size():
			rage=99
			tip="Finish the objective above!"
		else: finish()
func finish():
	if lesson:
		screen="boom"
		result_time=0
		data.tutorial=true
		save()
		beep(135,1.1,5.)
		return
	if mode==5 and player==1:
		first_score=elapsed
		first_moves=moves
		first_caught=watch.caught
		verdict="Player 1 finished in %.1fs"%elapsed
		screen="pass"
		return
	verdict=TITLES[persona] if !watch.caught else "Sleeping on the sofa!"
	if mode==5:
		var winner="Draw!" if is_equal_approx(first_score,elapsed) else ("Player 1 wins!" if first_score<elapsed else "Player 2 wins!")
		verdict="%s  %.2fs vs %.2fs"%[winner,first_score,elapsed]
		if first_score<elapsed:
			moves=first_moves
			watch.caught=first_caught
			elapsed=first_score
	if mode==6: verdict="Pillow ninja!"
	if mode==4: verdict="Perfect crime!"
	stars=clampi(3-ceili((moves-(2 if beginner else 0)-(rules.levels[level][4] if mode==0 else 6))/2.),1,3)
	if mode==8: stars=4-moves
	stars=maxi(1,stars-watch.caught)
	earned=stars*10
	data.coins+=earned
	if mode==0:
		data.stars[str(level)]=max(data.stars.get(str(level),0),stars)
		if level==rules.levels.size()-1 and data.stars.size()==rules.levels.size():
			var total=0
			for value in data.stars.values(): total+=int(value)
			verdict="Campaign complete!  %d / %d stars"%[total,rules.levels.size()*3]
	data.record[record_key()]=min(data.record.get(record_key(),elapsed),elapsed)
	save()
	screen="boom"
	result_time=0
	beep(135,1.1,5.)
func activate(key):
	beep(550)
	if lesson and screen=="run":
		match key:
			"skip": end_lesson()
			"lesson_settings":
				settings_from="run"
				screen="settings"
			"meter":
				if lesson.step==Lesson.METER: lesson.advance()
			"continue":
				if lesson.step in [Lesson.INTRO,Lesson.COMBO,Lesson.RETURN]:
					if lesson.step==Lesson.RETURN:
						watch.window=0
						watch.alert=80
						reaction="Parcel for next door. Again!"
					lesson.advance()
			"right":
				if lesson.step==Lesson.SWIPE:
					location=1
					feedback_age=10.
					space.queue_redraw()
					lesson.advance()
			"tactic": tactic()
		return
	match key:
		"tutorial": teach()
		"graduate":
			end_lesson()
			activate("mode0")
		"home":
			if lesson: end_lesson()
			else: screen="home"
		"settings":
			settings_from=screen
			screen="settings"
		"music","sound","motion","effects","vibration":
			data[key]=!data[key]
			if key=="vibration" and data[key] and !testing: Input.vibrate_handheld(40)
			save()
		"places": chapter=(chapter+1)%CHAPTERS.size()
		"outing_demo":
			mode=2
			sandbox_start=CHAPTER_ROOMS[chapter]
			start()
		"tactic": tactic()
		"second": start(true)
		"share":
			DisplayServer.clipboard_set("Last Nerve | %s | %s | %d stars | %d caught | %.1fs | https://sambreakgod.github.io/love-and-rage/"%[modes[mode],verdict,stars,watch.caught,elapsed])
			copied=true
		"play": screen="modes"
		"back":
			if lesson and screen!="settings":
				end_lesson()
				return
			screen={"settings":settings_from,"levels":"modes","select":"levels" if mode==0 else "modes","pause":"run"}.get(screen,"home")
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
			if location==8: reaction="Ah, the peace and quiet!"
			elif location==9: reaction="Best behaviour. Gran is here."
			elif location==10: reaction="Just one nice photo, please."
			elif location==11: reaction="How hard can one shelf be?"
			feedback_age=10.
			space.queue_redraw()
			tip=["Hold TV to spoil the score","Hold biscuit to dunk","Hold alarm for a flock","Lift the seat, then use the last roll","Tap scanner, then drag banana to it","Tap phone, then drag it to cake","Tap seat, then drag pillow to it","Tap juice, then drag parasol to it","Tap fire, then drag marshmallow to it","Tap gift, then drag sprout to it","Tap speaker, then drag mic to it","Tap shelf, then drag screws to it"][location]
		"locked": pass
		_:
			var n=key.trim_prefix("lv").to_int() if key.begins_with("lv") else key.right(1).to_int()
			if key.begins_with("mode"):
				mode=n
				sandbox_start=0
				chapter=0
				if mode==0:
					for i in LEVEL_START.size():
						if data.stars.size()>=LEVEL_START[i]: chapter=i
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
# Non-negative values are action IDs. Negative values indicate controls.
func suggestion():
	if lesson:
		match lesson.step:
			Lesson.SWIPE: return -3
			Lesson.BELL,Lesson.DODGE: return -2
		return Lesson.ACTIONS.get(lesson.step,-1)
	if watch.incoming>0: return -2
	if mode==6: return -1
	if !beginner and stalled<15 and goal>=plan.size(): return -1
	if goal<plan.size():
		var id=plan[goal]
		var delta_room=posmod(int(id/9)-location,rooms.size())
		if delta_room: return -4 if delta_room<=6 else -5
		if mode==0 and SNEAK_STEPS.get(level)==id and watch.window==0: return -2
		if !beginner and stalled<15 and id not in holds.values() and id!=1: return -1
		return id
	if mode==8: return last_nerve if int(last_nerve/9)==location else -4
	if active_watch and watch.alert>50 and watch.cooldown<=0: return -2
	if location==0 and history.slice(-1)==[0] and !used.has(1): return 1
	for slot in 7:
		if !used.has(location*9+slot): return location*9+slot
	return -4

func hint():
	var id=suggestion()
	if id==-2: return "Dodge now!" if watch.incoming else DISTRACTIONS[location]+" for two safe pranks"
	if id==-4: return "Swipe left or tap the right arrow"
	if id==-5: return "Swipe right or tap the left arrow"
	if id<0: return tip
	if mode==8 or goal<plan.size() or id==1: return action_hint(id)
	return "Tap the "+space.names[location*7+id%9].to_lower()

func cancel_press():
	pressed=false
	picked=-1
	space.drag=-1
	travel=0
	dragged=false
	space.queue_redraw()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and pressed: cancel_press()

func _input(event):
	if screen=="boom": return
	# Godot emulates mouse events for the primary touch. Use one path so a
	# synthetic click cannot count a second time after a touch release.
	if event is InputEventMouseMotion and pressed:
		var point=to_local(event.position)
		travel=maxf(travel,point.distance_to(down))
		if travel>22 and picked>=0 and location*9+picked in drops:
			space.drag=picked
			space.cursor=point-space.position
		return
	if !(event is InputEventMouseButton) or event.button_index!=1: return
	var p=to_local(event.position)
	if event.canceled:
		cancel_press()
		return
	if event.pressed:
		cancel_press()
		down=p
		held=0
		pressed=true
		picked=space.hit(p-space.position) if screen=="run" else -1
		return
	if !pressed: return
	var offset=p-down
	travel=maxf(travel,offset.length())
	pressed=false
	space.drag=-1
	space.queue_redraw()
	for b in buttons:
		if b[0].has_point(down):
			if travel<44 and b[0].has_point(p): activate(b[1])
			return
	if screen!="run": return
	var target=space.hit(p-space.position)
	if picked>=0 and drops.get(location*9+picked,-2)==target and travel>22:
		dragged=true
		prank(picked,true)
		dragged=false
	elif abs(offset.x)>112 and abs(offset.x)>abs(offset.y)*1.35 and (!lesson or lesson.step==Lesson.SWIPE):
		activate("left" if offset.x>0 else "right")
	elif picked>=0 and travel<=32 and target==picked:
		prank(picked,held>.46)
	elif picked>=0 and location*9+picked in drops:
		tip="Missed! "+action_hint(holds.get(location*9+picked,1))
		if lesson and lesson.step==Lesson.REMOTE: lesson.error="Release the remote inside the green ring."
