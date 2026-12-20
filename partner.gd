extends "res://ink.gd"
var girl=false
var mood=0
var outfit=0
var phase=0.
var talking=false
func _draw():
	var skin="#ffb079" if !girl else "#df895c"
	var hair="#773520" if !girl else "#422036"
	var light="#bc5930" if !girl else "#793952"
	var shirt=[("#26c9bb" if !girl else "#ff507d"),"#a483ff","#ffab19"][outfit]
	var dark=["#138f93" if !girl else "#c22e67","#7046c9","#ed631c"][outfit]
	var a=mood
	var f=sin(phase*6)
	# Hood, shoulders and drawstrings
	oval(0,202,154,126,dark,9)
	oval(0,207,130,119,shirt)
	oval(0,110,136,59,shirt,8)
	oval(0,115,112,41,dark,5)
	for i in [-1,1]:
		line([i*104,128,0,171,i*39,147],K,6)
		line([i*39,165,i*43,213],K,11)
		line([i*39,165,i*43,213],W,6)
	# Hair silhouette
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
		oval(i*97,61,24,12,"#ed5953")
		for j in 3: line([i*97+j*9-7,56,i*97+j*9-11,65],"#b93942",3)
		var x=i*58
		oval(x,16,43,44,"#ffffff",6)
		if girl: line([i*98,5,i*115,-6,i*100,12,i*118,8],K,5)
		var pupil=x-i*13+8+sin(phase*2)*4
		oval(pupil,17,17-a*1.6,23-a*2,K)
		oval(pupil+4,10,5,6,W)
		if fmod(phase,3.4)<.14 and a<4:
			oval(x,16,44,45,skin)
			line([x-34,14,x,21,x+34,14],K,7)
		var tilt=a*6-5+sin(phase*4)*2
		line([i*13,-24+tilt,i*91,-26-tilt],K,16)
		if a>=3:
			line([i*5,-40,i*9,-54,i*23,-57],K,4)
	oval(4,48,12,7,"#bd4235")
	if a==0:
		line([-32,76,-14,87,9,89,33,76],K,6)
	elif a==1:
		line([-30,90,14,81,32,85],K)
	elif a<4 and !talking:
		box(0,90,103,34,W,16,6)
		line([-47,90,47,90],K,3)
		for j in [-24,0,24]: line([j,77,j,101],K,3)
	else:
		oval(0,92,54,32+4*f,K,2)
		oval(0,107,34,11,"#ff6083")
		box(0,74,78,14,W,6,0)
	for i in [-1,1]:
		var x=i*(136-a*6)
		var y=218-a*17+i*f*(a+1)
		oval(x,y+45,51,59,shirt,7)
		if a>=2:
			oval(x,y,45,42,skin,7)
			for j in [-1,0,1]:
				oval(x+j*24,y-19,16,24,skin,4)
			oval(x-i*24,y+9,26,16,skin,5,i*.6)
	if a>=3:
		for j in 3:
			oval(179+j*15+sin(phase*7+j)*5,-45-j*21+sin(phase*8-j)*10,11+j*6,11+j*6,W,4)
