extends RefCounted

# All timers advance on the round clock, so pausing freezes the opportunity.
const NOISY=[2,5,8,15,19,22,25,31,33,35,36,38,41,44,49,56,58,64,65,67,68,69,72,73,76,85,92,93,96,98,102,105]
var alert=0.
var window=0.
var cooldown=0.
var cover=0
var incoming=0.
var guarded=-1
var guard_time=0.
var caught=0
var dodges=0
var last=-1
var revenge=false
var volley=4.

func tick(dt):
	window=maxf(0,window-dt)
	cooldown=maxf(0,cooldown-dt)
	guard_time=maxf(0,guard_time-dt)
	if guard_time==0: guarded=-1
	if incoming>0:
		incoming=maxf(0,incoming-dt)
		if incoming==0:
			guarded=last
			guard_time=5
			alert=25
			return "hit"
	elif revenge:
		volley-=dt
		if volley<=0:
			volley=5.
			incoming=1.9
			return "attack"
	else:
		alert=maxf(0,alert-dt*5)
	return ""

func distract():
	if incoming>0:
		incoming=0
		alert=12
		dodges+=1
		return "dodge"
	if cooldown>0 or revenge: return ""
	cooldown=10
	window=5
	cover=2
	alert=0
	guarded=-1
	return "bell"

func attempt(id,repeats,unseen=false):
	if incoming>0: return "incoming"
	if window>0:
		cover-=1
		if !cover: window=0
		return "safe"
	if guarded==id: return "guarded"
	last=id
	var cost=49 if id in NOISY else 35
	if unseen and id not in NOISY: cost=12
	alert+=cost+mini(repeats,2)*18
	if alert>=100:
		alert=100
		caught+=1
		incoming=2.
		return "caught"
	return "seen"
