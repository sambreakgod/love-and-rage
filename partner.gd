extends "res://ink.gd"
var walking=false
var gaze=0.
var stride=0.
var profile=-1
var girl=false
var mood=0
var outfit=0
var phase=0.
var talking=false
var laugh=false
func _draw():
	var skin="#ffb079" if !girl else "#df895c"
	var hair="#773520" if !girl else "#422036"
	var light="#bc5930" if !girl else "#793952"
	var shirt=[("#26c9bb" if !girl else "#ff507d"),"#a483ff","#ffab19"][outfit]
	var dark=["#138f93" if !girl else "#c22e67","#7046c9","#ed631c"][outfit]
	if profile>=0 and !outfit:
		shirt=["#14c6bc","#ef5042","#9587f3","#f44a86","#5bd359","#7943da","#fff5d0","#ff943c","#428ad7","#e24c94"][profile]
		dark=Color(shirt).darkened(.32)
		if profile in [2,5,8]:
			hair="#332039"
			light="#60436a"
		elif profile in [3,7,9]:
			hair="#a04424"
			light="#ee8237"
	var a=mood
	var f=sin(phase*(5+a*1.5))
	var voice=sin(phase*23)
	var breath=sin(phase*3)*4
	if walking:
		oval(0,419,159,21,"#29162a56")
		for side in [-1,1]:
			var foot=side*(65+stride*19)
			var lift=max(0.,side*stride)*31
			line([side*50,259,foot,390-lift],K,75)
			line([side*50,259,foot,390-lift],"#393656",57)
			line([foot-14,336,foot+9,343],"#64577d",6)
			oval(foot+side*14,394-lift,48,25,W,8)
			oval(foot+side*14,390-lift,44,19,shirt)
			line([foot-32,403-lift,foot+33,403-lift],K,4)
			for j in 2: line([foot+side*j*11,377-lift,foot+side*(j*11+6),387-lift],W,5)
	# Hood, shoulders and drawstrings
	oval(0,202,154,126,dark,9)
	oval(-7,197,130,115,shirt)
	poly([-68,241,65,241,95,283,65,301,-65,301,-95,283],dark,5)
	line([-66,247,-85,278, -61,264],"#ffffff65",6)
	line([66,248,85,279],K,5)
	line([-63,302,-38,313,38,313,62,302],K,5)
	oval(0,262,29,29,W,5)
	star(0,262,23,shirt,5,.5,3)
	if profile==1: label("11",0,262,32,K)
	if profile==4: line([-19,261,19,261],K,8)
	if profile==8: line([-12,258,-4,270,14,250],K,6)
	oval(0,110,136,59,shirt,8)
	oval(0,115,112,41,dark,5)
	for i in [-1,1]:
		line([i*104,128,0,171,i*39,147],K,6)
		line([i*39,165,i*43,213],K,11)
		line([i*39,165,i*43,213+breath],W,6)
		oval(i*43,215+breath,6,9,Y,3)
		line([i*106,155,i*59,181],dark,7)
	# Hair silhouette
	if profile==7:
		for i in range(-2,3):
			oval(i*65,-76+abs(i)*32,66,123,hair,8)
	if girl:
		oval(-49,-149,84,70,hair,9,-.22)
		oval(-68,-175,47,19,light,0,-.35)
		oval(-35,-113,72,27,shirt,6)
		oval(0,-14,166,147,hair,9)
	else:
		poly([-145,21,-175,-60,-150,-57,-181,-120,-120,-104,-138,-162,-70,-145,-59,-193,2,-157,98,-188,80,-148,161,-164,135,-117,182,-109,143,-56,154,25],hair,10)
	for i in [-1,1]:
		oval(i*139,37,32,36,skin,8)
		oval(i*143,40,14,17,"#c45345")
		if girl: oval(i*155,68,11,11,Y,4)
	oval(0,13,141,125,skin,9)
	oval(0,6,138,118,["#ffbc83" if !girl else "#f6a06b","#ffa066","#ff875f","#ff6a52","#ff493c"][a])
	if girl:
		oval(-83,-68,83,36,hair,5,-.86)
		oval(67,-81,107,43,hair,5,.50)
		oval(77,-101,49,13,light,0,.46)
		oval(-96,-83,34,10,light,0,-.88)
	else:
		poly([-143,-5,-152,-79,-77,-132,102,-126,145,-68,136,-6,106,-55,40,-45,55,-71,-53,-39,-45,-69,-113,-48,-126,4],hair,6)
		poly([-131,-87,-144,-104,-89,-98,-112,-140,-52,-121,-48,-161,-4,-126,66,-157,43,-122,130,-144,98,-108,24,-98,37,-115,-55,-91,-46,-107],light,0)
	for i in [-1,1]:
		oval(i*98,61,27,14,"#ed5953")
		for j in 3: oval(i*(66+j*14),68+j%2*6,3,3,"#9e4329")
		if !girl:
			for j in 5:
				var stubble=i*(39+13*j)
				line([stubble,114-6*j,stubble+i*3,107-6*j],"#83242188",4)
		for j in 3: line([i*97+j*9-7,56,i*97+j*9-11,65],"#b93942",3)
		var x=i*58
		oval(x,19,46,48,"#bd4a36")
		oval(x,16,45,45,"#ffeed7",6)
		oval(x+2,10,41,37,"#ffffff")
		if girl: line([i*98,5,i*115,-6,i*100,12,i*118,8],K,5)
		var pupil=x-i*11+(gaze*14 if walking else 8+sin(phase*2)*4)
		oval(pupil,17,17-a*1.6,23-a*2,K)
		oval(pupil,23,9,10,"#633249")
		oval(pupil+4,10,6,7,W)
		oval(pupil-5,21,3,3,W)
		if laugh or (fmod(phase,3.4)<.14 and a<4):
			oval(x,16,44,45,skin)
			line([x-34,14,x,21,x+34,14],K,7)
		var tilt=a*6-5+sin(phase*4)*3+(voice*5 if talking else 0)
		line([i*13,-24+tilt,i*78,-28-tilt,i*97,-22-tilt],K,17)
		line([i*19,-28+tilt,i*76,-32-tilt],hair,6)
		if a>=3:
			line([i*5,-40,i*9,-54,i*23,-57],K,4)
	oval(4,50,20,13,"#c4553d",3)
	oval(1,45,17,10,"#ff9566")
	oval(-4,42,7,3,W)
	if laugh or talking or a==4:
		var opening=29+(11*voice if talking or laugh else f*4)
		var width=47+a*5
		oval(0,97,width,opening,K,5)
		oval(0,97+opening*.5,width*.66,opening*.4,"#f44861")
		box(0,101-opening,width*1.48,14,W,6,0)
		if a==4: line([-31,111,0,108,30,111],W,7)
	elif a==0:
		line([-45,75,-23,90,14,94,49,74],K,7)
		line([41,70,54,77],K,5)
	elif a==1:
		line([-38,94,14,82,40,87],K,7)
	else:
		box(0,92,112,39,W,16,6)
		line([-51,92,51,92],K,3)
		for j in [-24,0,24]: line([j,77,j,107],K,3)
	for i in [-1,1]:
		var x=i*(136-a*6)
		var y=225-a*19+i*f*(a+1)*3
		line([i*124,175,x,y+43],K,97)
		line([i*124,175,x,y+43],dark,81)
		oval(x-6,y+37,41,53,shirt)
		line([x-24,y+47,x+18,y+57],dark,7)
		box(x,y+21,78,32,dark,14,5)
		if a<2 and !talking:
			oval(x,y,36,30,skin,6)
			for j in [-1,0,1]:
				oval(x+j*19,y-12,11,17,skin,3)
			oval(x-i*20,y+7,20,13,skin,4,i*.7)
		else:
			oval(x,y,45,42,skin,7)
			for j in [-1,0,1]:
				oval(x+j*24,y-19,16,24,skin,4)
			oval(x-i*24,y+9,26,16,skin,5,i*.6)
	if a>=3:
		for j in 3:
			oval(179+j*15+sin(phase*7+j)*5,-45-j*21+sin(phase*8-j)*10,11+j*6,11+j*6,W,4)
	accessory()

func accessory():
	match profile:
		0:
			box(0,-91,258,25,"#84ffe7",10,6)
			for i in 3: star(-140+18*i,-104-i%2*22,13,W,4,.33,3)
		1:
			oval(0,-145,126,58,R,8)
			oval(28,-111,126,22,"#f65c54",6)
			star(0,-155,28,W)
			line([-92,132,-34,155,34,155,92,132],K,35)
			line([-92,132,-34,155,34,155,92,132],R,24)
			for x in [-24,24]: line([x,145,x,165],W,10)
		2:
			poly([-131,-130,-36,-227,121,-174,161,-94,77,-130,9,-119],"#957ae4",7)
			oval(160,-87,24,24,W,6)
			box(0,-104,165,57,"#ab89f5",28,6)
			label("Z z z",0,-104,35,W)
		3:
			for side in [-1,1]:
				oval(67*side,-113,58,37,"#682856",8)
				line([side*47,-102,side*78,-132],"#ffbed4",7)
			box(-100,-103,79,62,R,19,6)
			poly([-116,-80,-113,-60,-91,-80],R,4)
			oval(-110,-109,12,12,W)
			oval(-90,-109,12,12,W)
			poly([-122,-108,-78,-108,-100,-85],W,0)
		4:
			for side in [-1,1]: oval(side*145,236,55,17,G,6)
			box(0,-88,285,47,G,19,6)
			line([-130,-89,130,-89],W,7)
		5:
			draw_arc(v(0,18),170,PI,TAU,44,Color(K),25,true)
			draw_arc(v(0,18),170,PI,TAU,44,Color(B),12,true)
			for side in [-1,1]: box(side*159,26,52,93,"#9469fa",22,7)
			line([157,56,130,94,83,94],K,9)
			box(82,94,39,24,B,12,5)
		6:
			for x in [-51,0,51]: oval(x,-161,42,41,W,5)
			box(0,-124,157,55,W,12,5)
			line([-49,-130,49,-130],"#e8cba8",6)
		7:
			for i in 6:
				oval(-101+28*cos(i*PI/3),-99+28*sin(i*PI/3),17,17,W,4)
			oval(-101,-99,19,19,Y,4)
		8:
			for x in [-1,1]: poly([0,185,x*45,167,x*45,211],R,6)
			oval(0,186,13,13,Y,5)
			for side in [-1,1]: draw_arc(v(side*59,18),51,0,TAU,40,Color(K),8,true)
			line([-9,12,9,12],K,7)
		9:
			for side in [-1,1]:
				poly([side*12,-91,side*76,-123,side*108,-69,side*75,-50,side*12,-65],"#ff559d",6)
			oval(0,-79,23,23,Y,5)
