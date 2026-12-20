extends "res://ink.gd"
var id=0
var on=false
func _draw():
	match id:
		0:
			box(0,0,227,144,K)
			box(0,0,206,120,R if on else G)
			label("SOAP" if on else "2 - 1",0,0,43,W,7)
		1:
			box(0,0,54,112,"#484563")
			for i in 6: oval(i%2*20-10,int(i/2)*21-15,7,7,W)
			oval(-10,-36,7,7,R)
		2:
			box(0,0,92,111,R,9)
			oval(0,0,38,28,Y,4)
			label("CRISP",0,0,18)
		3,20:
			box(0,0,134,93,Y if id==3 else W,25)
			star(0,0,30,R)
		4:
			for i in ([-35,53] if on else [0,40]):
				line([i, -38,i,10,i-24,24],K,39)
				line([i,-38,i,10,i-24,24],B,29)
				line([i-12,-24,i+12,-24],W,7)
		5:
			box(0,-39,94,46,K)
			box(0,0,175,85,B)
			for i in [-51,51]:
				oval(i,0,29,29,K)
				oval(i,0,14,14,"#8869c9")
			box(0,0,34,28,W,4)
		6,16:
			line([0,0,0,102],K,13)
			box(0,94,101,22,R)
			poly([-44,-56,44,-56,75,39,-75,39],W if on else Y)
		7,11:
			var h=167 if id==7 else 250
			box(0,0,177,h,W)
			box(-40 if on else 0,-24,158,h-65,Y if id==7 else B)
			line([48,-25,48,6],K,10)
		8:
			oval(41,0,26,23,W,6)
			box(0,1,88,85,W,21)
			oval(0,-32,40,11,"#ffe3aa" if on else "#ad6538",4)
			label("TEA",0,8,24,R)
		9:
			oval(0,0,51,48,"#e49743",6)
			for i in 7: oval(29*cos(i),29*sin(i),6,6,K)
			oval(0,0,9,9,K)
		10:
			for y in [22,1,-20]: oval(0,y,72,18,W,5)
		12:
			box(0,0,111,67,"#a64639")
			box(0,-23,115,36,"#ff86bc")
			oval(0,-47,16,16,R,4)
			if on: line([-45,-22,28,-13,-27,2,41,16],"#e41d31",11)
		13:
			line([0,0,93,-33],K,19)
			oval(0,0,63,39,"#68627c",8)
			oval(0,0,46,26,K)
		14:
			box(0,0,279,94,B,26)
			for x in [-84,0,84]: star(x,0,25,Y)
		15:
			for x in [-36,36]: oval(x,-38,29,22,R,5)
			oval(0,0,47,47,W,7)
			line([0,-32,0,0,25,13])
		17:
			poly([-16,-42,-65,-22,-51,9,-35,1,-35,44,35,44,35,1,51,9,65,-22,16,-42,0,-24],G)
		18: label("Zzz",0,0,59,W,10,5,-.2)
		19:
			box(0,0,193,155,B)
			for i in [-1,1]: box(i*(88 if on else 49),0,42 if on else 94,164,"#ed6287")
	if on and id in [5,15,18]:
		line([-55,-25,-75,-42,-59,-49,-73,-68],K,5)
		line([55,-25,75,-42,59,-49,73,-68],K,5)
	if on: oval(37,-34,11,11,G,3)
	else: star(42,-39,16,W,4,.31,2)
