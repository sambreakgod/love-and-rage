extends "res://ink.gd"
var id=0
var on=false
var extra=false
var frame=0
func _ready():
	var sparkle=preload("res://ink.gd").new()
	add_child(sparkle)
	sparkle.draw.connect(func():
		sparkle.star(0,0,18,W,4,.32,4)
		sparkle.oval(0,0,4,4,Y)
	)

# A small reflected edge and a bottom shade keep props legible against the sets.
func box(x,y,w,h,c,r=15,s=5,d=0):
	super.box(x,y,w,h,c,r,s,d)
	if s and w>45 and h>32:
		line([x-w*.32,y-h*.5+8,x+w*.24,y-h*.5+8],"#ffffff88",4)
		line([x-w*.35,y+h*.5-9,x+w*.35,y+h*.5-9],"#36102e35",7)
func oval(x,y,w,h,c,s=0,angle=0.,edge=K):
	super.oval(x,y,w,h,c,s,angle,edge)
	if s and w>22 and h>16:
		super.oval(x-.4*w,y-.49*h,w*.24,h*.11,"#ffffff8f",0,-.34)
func _draw():
	var pulse=sin(frame*.43)

	match id:
		0:
			for x in [-74,74]: line([x,53,x*1.2,78],K,11)
			box(0,0,233,150,W,18,0)
			box(0,0,227,144,K)
			box(0,0,206,120,R if on else G)
			if !on:
				for i in 5: box(i*40-80,0,20,105,"#25944955",0,0)
				draw_arc(Vector2.ZERO,36,0,TAU,24,Color(W),3)
				oval(pulse*70,37,10,10,W,3)
			else:
				for i in 6: oval(i*30-77,pulse*29*sin(i),13,13,"#ffffff44",2)
			line([-90,-27,-69,-48],"#ffffff88",6)
			label("SOAP" if on else "2 - 1",0,0,43,W,7)
		1:
			box(0,0,69,136,W,18,0)
			box(0,0,62,129,"#484563")
			oval(0,41,13,13,K,1)
			oval(0,41,7,7,Y)
			for i in 6: oval(i%2*20-10,int(i/2)*21-15,7,7,W)
			oval(-10,-36,7,7,R)
		2:
			poly([-56,-64,56,-64,47,-23,54,63,-56,63,-49,6],W,3)
			box(0,0,102,119,R,9)
			for y in [-49,49]:
				for x in range(-40,44,10): line([x,y-4,x,y+4],"#ffba65",4)
			if on:
				for i in 6: oval(-50+i*18,-69+i%2*11,10,6,Y,2,i*.8)
			oval(0,0,38,28,Y,4)
			label("CRISP",0,0,18)
		3,20:
			box(0,0,134,93,Y if id==3 else W,25)
			for x in [-51,51]:
				for y in [-32,32]: line([x,y,x*.76,y*.76],"#ab473d",4)
			star(0,0,32,R)
			if extra: box(48,-40,28,50,K,7,3)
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
				oval(i,0,14+pulse*3,14+pulse*3,"#8869c9")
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
			if id==11:
				box(-23,-53,63,47,W,4,3)
				label("MILK?",-23,-51,16)
				oval(-22,-73,9,9,R,3)
				oval(62,101,6,6,G if pulse>0 else Y)
		8:
			oval(41,0,26,23,W,6)
			box(0,1,88,85,W,21)
			oval(0,-32,40,11,"#ffe3aa" if on else "#ad6538",4)
			for i in [-1,1]:
				line([i*17,-56,i*17+pulse*8,-72,i*17,-87],"#ffffffcd",6)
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
			for j in 12: oval(37*cos(j*PI/6),37*sin(j*PI/6),3,3,K)
			line([0,-32,0,0,25,13])
			line([0,0,31*cos(frame*.1),31*sin(frame*.1)],R,3)
		17:
			poly([-16,-42,-65,-22,-51,9,-35,1,-35,44,35,44,35,1,51,9,65,-22,16,-42,0,-24],G)
		18: label("Zzz",0,0,59,W,10,5,-.2)
		19:
			box(0,0,193,155,B)
			for i in [-1,1]: box(i*(88 if on else 49),0,42 if on else 94,164,"#ed6287")
		21:
			box(0,-53,146,116,W,23)
			box(0,-93,45,12,B,5,3)
			box(0,53,99,74,W,14)
			oval(0,20,89,48,W,6)
			oval(0,5,89,39,"#a4efff",6)
			if on:
				oval(0,-54,66,64,W,6)
				oval(0,-54,45,42,"#82cef7",5)
			else: oval(0,-3,90,38,W,6)
		22:
			line([-62,0,67,0],K,14)
			if on:
				box(0,0,97,39,"#c18252")
				line([18,18,9,47,35,65],W,13)
			else:
				box(0,39,98,106,W,6)
				box(0,0,111,89,W,18)
				oval(-44,0,24,42,W,5)
				oval(-44,0,11,19,"#bc7852",4)
		23:
			box(0,0,126,169,"#fb667b",15)
			for y in [51,65]: line([-57,y,57,y],W,7)
			line([-33,-72,-33,28],"#d8416b",6)
		24:
			box(0,56,49,31,B,7)
			var pinch=12 if on else 34
			poly([-43,-71,43,-71,pinch,-10,28,28,17,46,-17,46,-28,28,-pinch,-10],W,5)
			line([-23,-48,24,-48],R,14)
			if on: line([0,73,6,83,48,71],W,10)
		25:
			oval(0,17,57,36,Y,5)
			oval(25,-20,35,34,Y,5)
			oval(57,-13,19,10,"#ff7939",4)
			oval(33,-26,6,8,K)
			oval(-16,17,26,14,"#ffad26",3,.25)
			if on: line([58,-40,72,-57,82,-45,93,-66],K,5)
		26:
			box(0,-48,43,36,"#a064ea",9)
			box(0,9,97,110,"#fc83c9",25)
			label("SUDS",0,12,24)
			for i in 3: oval(18+i*12,-39-i*15,7+i*3,7+i*3,W,3)
		27:
			line([-84,96,-84,-24,-66,-43,0,-43,0,-12],K,22)
			line([-84,96,-84,-24,-66,-43,0,-43,0,-12],W,11)
			oval(0,0,58,23,W,5)
			box(0,17,130,23,"#609cd2",11)
			for i in 5:
				var x=i*23-46
				line([x,36,x,102+12*pulse if on else 50],"#208fd5",7)
		28:
			for x in [-55,55]: oval(x,67,16,16,"#8091af",6)
			line([-115,-79,-86,-79,-56,44,79,44],K,13)
			poly([-83,-57,95,-57,72,22,-61,22],B)
			for x in [-38,0,38]: line([x,-54,x,20],K,5)
			line([-70,-17,83,-17],K,5)
			line([-115,-79,-86,-79],R,8)
			if extra:
				box(10,-49,88,80,Y,8)
				label("OATS",10,-48,23)
		29:
			box(0,0,120,147,Y,7)
			label("OATS",0,-35,30,R,4)
			oval(0,23,45,29,W,4)
			for i in 6: oval(23*cos(i),23+13*sin(i),8,8,"#e29130",3)
		30:
			box(0,0,152,131,"#4a4b70")
			box(0,-24,124,59,G if on else B,10)
			label("x2" if extra else "BEEP" if on else "SCAN",0,-24,28)
			box(0,33,99,18,R,5,3)
			line([pulse*40,25,pulse*40,42],W,4)
		31,34,41:
			box(0,0,108,138,W,8)
			label(["LIST","TILL","BILL"][[31,34,41].find(id)],0,-40,25)
			for j in 3: line([-34,j*22-7,31,j*22-7],K,4)
			if on and id==31:
				for i in [-1,1]: line([i*41,-51,-i*41,53],R,10)
			elif on: label("£?!",2,32,43,R,5)
		32:
			line([-56,-36,-38,-2,-12,18,22,18,52,1,61,-28],K,38)
			line([-56,-36,-38,-2,-12,18,22,18,52,1,61,-28],Y,26)
			line([-56,-36,-62,-50],K,10)
		33:
			box(-18,36,25,60,K)
			poly([-57,-23,-13,-23,57,-58,57,44,-13,13,-57,13],R)
			oval(55,-7,20,51,W,5)
			oval(55,-7,11,34,K)
			if on: label("!!!",101,-9,40,Y,5)
		35:
			box(0,0,141,169,"#205b5b",11)
			box(0,0,117,146,"#1b444f",7,3)
			label("MENU",0,-35,30,Y)
			for j in 3: line([-36,1+j*20,36,j*20],W,5)
		36:
			for i in range(-3,4):
				if !extra or i%2==0: box(i*14,-31+9*(i%2),17,84,Y,4,3)
			poly([-58,-26,58,-26,42,51,-42,51],R)
			star(0,10,25,Y)
		37:
			box(0,22,147,45,"#f3a343",20)
			box(0,5,160,31,"#68313e")
			box(0,-12,158,20,G)
			box(0,-27,149,22,Y)
			oval(0,-42,73,12 if on else 34,"#f7a744",5)
			for i in 5: oval(i*21-42,-45+i%2*6,5,3,W)
			if extra:
				for i in 3: box(i*17-15,20,18,65,Y,5,3)
		38:
			box(0,0,102,166,K)
			box(0,-6,80,126,"#b490ff",6)
			oval(0,-12,29,29,B,6)
			oval(0,-12,14,14,K)
			if on: star(-47,-63,41,Y,8,.41)
		39:
			oval(0,6,57,45,Y,6)
			box(0,34,140,19,W)
			line([0,-42,0,-57],K,8)
			box(0,-59,36,14,Y)
			oval(27,-17,7+pulse*2,6,W)
		40:
			box(0,9,124,67,"#a74e52")
			box(0,-14,129,30,"#ffa4bb")
			oval(0,-28,63,19,W,5)
			if !on: oval(0,-54,20,20,R,5)
			if extra:
				for x in [-77,77]: star(x,-41,25,Y,4)
		42:
			box(0,-92,76,80,"#7c87a6",13)
			box(0,-95,54,45,K)
			for x in [-54,54]: oval(x,88,14,18,K)
			box(0,0,176,171,"#8254dc",26)
			box(0,-14,151,102,"#ac86ff",18)
			if extra: gnome(0,-40,.75)
			box(0,43,149,60,"#7041c6")
			star(-33,40,25,Y)
		43: gnome(0,0,1.)
		44:
			box(0,0,185,134,K,12)
			oval(-66,-38,6,6,Y if pulse>0 else G)
			label("GATES",0,-39,26,Y)
			label("LHR  07",0,-1,26,W)
			label("LBA  14" if !on else "DELAY",0,37,26,R if on else G)
		45:
			draw_arc(Vector2.ZERO,49,-.6,PI+.6,32,Color(K),53,true)
			draw_arc(Vector2.ZERO,49,-.6,PI+.6,32,Color("#ff74aa"),41,true)
			for x in [-42,42]: oval(x,-26,20,21,"#ff74aa",5)
		46:
			draw_arc(Vector2.ZERO,55,PI,TAU,32,Color(K),23,true)
			draw_arc(Vector2.ZERO,55,PI,TAU,32,Color(Y),12,true)
			for x in [-52,52]: box(x,18,44,74,"#5b67b1",16)
		47:
			for x in [-49,49]: line([x,40,x,78],K,13)
			box(0,-21,148,111,"#4971c6",24)
			box(0,35,178,48,"#7eaaff")
			if extra: oval(0,9,57,26,"#ff74aa",5)
		48:
			box(0,0,122,153,W,8)
			box(0,-48,113,39,R,5,0)
			label("QUIZ",0,-48,27,W)
			label("?",0,17,75,B,6)
		49:
			for x in [-57,57]: line([x,49,x,98],K,16)
			poly([-92,54,-67,-91,67,-91,92,54],W)
			for x in [-45,0,45]: box(x,-21,23,130,R,1,0)
			box(0,58,205,39,W,10)
			if extra:
				box(0,1,145,69,B)
				label("MINE",0,1,29,W,4)
		50:
			box(0,0,148,104,B)
			for x in [-51,51]: line([x,-45,x,45],W,10)
			star(0,0,33,Y)
		51:
			line([0,-24,15,-83,56,-93],K,9)
			poly([-66,-58,66,-58,42,67,-42,67],"#ff802f")
			oval(0,-55,62,14,Y,5)
			oval(-49,-57,29,29,"#a5ee62",5)
			oval(23,-11+pulse*15,6,7,W)
			label("OJ",0,6,34,W,5)
			if extra:
				line([0,-64,-14,-107],K,5)
				poly([-66,-96,-15,-134,39,-96],"#fc4681",4)
		52:
			line([0,-29,0,94],K,11)
			for i in 4:
				poly([0,-84,-109+i*54,0,-55+i*54,0],R if i%2 else W,4)
				oval(-82+i*54,0,27,18,R if i%2 else W,4)
		53:
			oval(0,12,86,46,"#ff77a5",6)
			oval(0,4,45,19,"#18b7c9",5)
			line([-58,9,-63,-47,-48,-72],K,37)
			line([-58,9,-63,-47,-48,-72],"#ff77a5",27)
			oval(-45,-73,29,23,"#ff77a5",5)
			oval(-37,-78,5,6,K)
			poly([-23,-71,2,-61,-20,-54],Y,4)
		54:
			oval(0,0,64,64,R,6)
			oval(0,0,37,64,W,0,.5)
			oval(0,0,17,64,B,0,.5)
			oval(14,-29,18,18,Y,4)
		55:
			line([-37,-22,-68,-83],K,7)
			box(0,0,140,92,Y)
			oval(-26,0,30,30,K)
			oval(-26,0,17,17,"#886cb2")
			box(34,-12,43,21,W,6)
			oval(33,18,11,11,R,4)
		56:
			poly([-116,79,-3,-104,51,-94,127,62,110,79],Y)
			poly([-116,79,-3,-104,92,79],"#ff8237")
			poly([-65,79,-8,-44,44,79],K)
			if extra:
				for i in 6: oval(i*27-87,91+16*(i%2),16,8,"#713d31",3)
		57:
			for x in [-32,31]:
				box(x,-8,53,110,G,8)
				box(x-11,35,77,48,G,13)
				line([x-46,56,x+23,56],"#532b26",15)
				line([x-21,-36,x+21,-36],Y,9)
		58:
			for i in [-1,1]:
				line([i*67,56,-i*70,20],K,34)
				line([i*67,56,-i*70,20],"#94503a",23)
			poly([-72,8,-54,-57,-29,-23,-9,-107,22,-59,29,-28,64,-63,78,0,42,44,-43,44],"#ff6135")
			poly([-44,12,-22,-28,-13,-9,10,-58+13*pulse,39,8,27,33,-28,33],Y,2)
		59:
			line([-43,-49,60,66],K,16)
			line([-43,-49,60,66],"#c78343",8)
			box(-19,-29,93,81,"#67362f" if extra else W,25)
			if extra: line([-44,-32,-34,-44,-19,-31,-5,-47,9,-31],"#31172b",6)
		60:
			oval(-6,40,65,57,"#fd9634",6)
			oval(-6,-9,49,46,"#fd9634",6)
			box(-6,-70,27,115,"#af583d",6)
			box(-6,-122,44,42,Y,8)
			oval(-6,11,26,26,K)
			line([-6,-118,-6,67],W,4)
		61:
			oval(0,-36,34,44,K)
			box(0,2,87,94,W if on else Y)
			oval(0,9,20,27+pulse*5,"#ff8f26")
			for y in [-43,50]: box(0,y,106,23,R,7)
		62:
			box(0,0,151,115,W,7)
			line([-20,-48,-20,51,20,51,20,-48],B,12)
			line([-51,-30,22,28,50,-24],K,4)
			label("X",46,-24,37,R)
		63:
			oval(0,5,82,62,"#71373b",6)
			oval(0,-23,78,36,"#a95830" if extra else W,5)
			for i in [-1,1]: oval(i*25,-57,28,13,G,4,i*-.5)
			oval(0,-55,15,15,R,4)
			if extra:
				for x in [-40,10,41]: line([x,-9,x,23],"#a95830",14)
		64:
			oval(44,0,34,30,W,6)
			poly([-65,-39,34,-39,46,35,-23,35],W)
			oval(-15,-38,52,16,"#874132",5)
			label("GRAVY",-3,6,21)
		65:
			box(0,9,137,115,R,9)
			box(0,-36,154,34,R,8)
			box(0,6,30,118,Y,4)
			for i in [-1,1]: oval(i*25,-65,29,16,Y,4,i*-.4)
			if extra: oval(0,5,36,33,G,5)
		66:
			oval(0,0,58,54,"#8cdc46",6)
			for i in [-1,1]:
				oval(i*24,17,21,43,"#53ad46",4,i*.8)
		67:
			for i in [-1,1]: poly([i*41,0,i*93,-39,i*93,39],G)
			box(0,0,101,63,R,7)
			star(0,0,26,Y)
		68:
			poly([-73,41,-73,-42,-40,-7,0,-59,40,-7,73,-42,73,41],Y)
			oval(0,12,12,14,R,4)
		69:
			for j in (2 if on else 5):
				oval(cos(j*1.3)*54,sin(j*1.3)*21,31,23,"#f6a536",5,j*.6)
		70:
			oval(0,49,98,21,"#dbad54",5)
			for i in 3:
				var y=20-i*50
				var w=172-40*i
				box(0,y,w,60,W,14)
				box(0,y+14,w-6,14,"#ff799c",5,0)
				for j in [-1,0,1]: oval(j*w*.28,y-9,6,6,Y,2)
			if extra: gnome(0,-136,.45)
			else:
				for x in [-10,10]: oval(x,-122,14,14,Y,4)
		71:
			if extra:
				oval(0,0,64,23,"#eccede",5)
				label("KEITH",0,0,23)
			else: gnome(0,-3,.82)
		72:
			box(0,0,136,178,"#534068",15)
			for y in [-49,28]:
				var r=24 if y<0 else 41
				oval(0,y,r,r,"#a181cb",6)
				oval(0,y,r*.52+pulse*3,r*.52+pulse*3,B if extra else K)
			if extra:
				for x in [-82,82]:
					line([x,-25,x,-59,x+17,-66],K,8)
					oval(x-10,-23,13,10,Y,4)
		73:
			line([-37,48,21,-21],K,36)
			line([-37,48,21,-21],"#8769be",22)
			oval(26,-29,37,37,"#a3c0dc",6)
			for i in [-12,0,12]: line([6,i-30,45,i-30],K,4)
		74:
			for i in [-1,0,1]:
				line([0,69,42*i,-20],K,16)
				line([0,69,42*i,-20],G,7)
				var y=-47+abs(i)*33
				oval(i*42,y,36,35,[W,R,"#f68bc2"][i+1],5)
				oval(i*42,y,15,15,Y,4)
			box(0,41,49,21,R,6)
		75:
			box(0,-36,55,54,K,7)
			box(0,0,148,93,"#736196",15)
			oval(0,0,34,34,B,6)
			oval(7,-7,13,13,W)
			if on: star(48,-47,46,Y,8,.45)
		76:
			poly([-31,-21,33,46,66,1,0,-52],Y)
			oval(-16,-37,31,16,R,5,-.75)
			for i in 5: star(-55+16*i,-57+sin(i)*18,12,[G,B,W][i%3],4)
		77:
			for x in [-74,74]: box(x,69,19,54,K)
			box(0,-16,190,119,"#277872",29)
			box(0,29,219,67,"#24af9b",18)
			for x in [-95,95]: box(x,9,44,84,G,15)
			if extra: box(0,1,65,46,W,3)
			box(0,23,153,41,G,15)
			line([0,6,0,39],K,4)
		78:
			box(0,0,115,138,W,7)
			label("STEP",0,-44,23)
			label("47" if on else "1",0,4,49,R)
			line([-32,42,29,42],K,5)
			if extra: line([-43,-46,46,50],R,8)
		79:
			box(0,0,176,249,"#f5d59a",9)
			box(0,0,140,216,"#80523e",2)
			for y in [-40,38]:
				var slant=23 if extra else 0
				line([-74,y-slant,74,y+slant],K,24)
				line([-74,y-slant,74,y+slant],"#f5d59a",13)
			for i in 3: box(-46+28*i,-72,25,48,[G,B,Y][i],4,4)
			if extra: label("?!",21,67,46,Y,6)
		80:
			box(0,0,130,99,"#c8e3f7",14)
			for x in [-37,0,37]:
				line([x,-15,x,29],K,13)
				box(x,-19,30,21,"#8390a9",4,4)
				for y in [0,11,22]: line([x-9,y,x+8,y-5],K,4)
		81:
			poly([-65,-16,47,-16,78,0,47,16,-65,16],Y)
			box(-58,0,30,37,R,3)
			poly([59,-10,78,0,59,10],K,2)
		82:
			line([0,0,0,122],K,12)
			box(0,116,105,22,K)
			oval(0,12,29,28+pulse*2,W,5)
			poly([-43,-57,43,-57,73,19,-73,19],W if on else "#ff7849")
		83:
			box(31,0,111,27,W,2)
			for x in [21,40,59,78]: line([x,-8,x,3],K,4)
			box(-22,0,98,91,Y,19)
			oval(-22,0,31,31,K)
			label("5m",-22,0,21,W)
	details()
	if on and id in [5,15,18,53,55,60,67,72]:
		line([-55,-25,-75,-42,-59,-49,-73,-68],K,5)
		line([55,-25,75,-42,59,-49,73,-68],K,5)
	var marker_x=-42 if id==25 else 37
	if on: oval(marker_x,-34,11,11,G,3)
	get_child(0).position=v(marker_x,-39)

# Small prop-specific seams, reflections and consequences. These draw only
# when an item changes or advances its own short animation.
func details():
	match id:
		0:
			for j in 6: line([-88,50-j*18,88,50-j*18],"#ffffff12",2)
			oval(78,65,4,3,R)
		1:
			for j in 3: oval(j*12-10,-36,4,5,[R,Y,G][j])
		3,20:
			for j in range(-36,40,13): line([j,34,j+6,34],"#9a4537",2)
		4:
			for x in ([-35,53] if on else [0,40]):
				line([x-11,-34,x+11,-34],R,5)
				oval(x-22,22,10,10,W)
		5,55:
			for j in range(-2,3): line([j*4,-6,j*4,6+j%2*4],K,2)
		6,16,82:
			for j in [-2,-1,1,2]: line([j*15,-47,j*23,14],"#8a353841",6)
			line([52,40,52,82],K,3)
			oval(52,85,7,9,Y,3)
		7:
			line([-65,43,65,43],K,4)
			oval(0,60,7,6,Y,3)
		9:
			for j in 16: oval(cos(j*PI/8)*42,sin(j*PI/8)*39,3,3,"#fcd486")
			if on:
				for j in 5: oval(j*17-31,55+j%2*9,5,4,Y,2)
		10:
			for y in [-20,1,22]: line([-36,y+10,31,y+10],"#6994c1",3)
		12,40:
			for x in [-40,-20,0,20,40]: oval(x,-10,7,8,"#ff97c1")
			line([-47,18,47,18],"#ffd698",6)
		13:
			oval(-7,-7,32,12,"#ffffff18")
			for x in [60,71,82]: line([x,-24,x+3,-16],"#ffc343",4)
		14,50:
			for j in range(-40,44,14): line([j,34,j+8,34],W,3)
		17:
			line([-15,-37,0,-24,15,-37],W,4)
			for y in [-4,10,24]: oval(0,y,3,3,K)
		18:
			for i in 3: oval(45+i*11,-25-i*12,4+i,4+i,W,2)
		19:
			line([-103,-78,103,-78],K,10)
			for j in [-1,1]:
				for x in [0,13]: line([j*(72+x),-64,j*(69+x),57],"#98214f67",5)
		21:
			line([-55,-73,-55,-42],"#bcdcea",8)
		22:
			if !on:
				for j in 5: line([j*13-25,59,j*13-19,59],"#98697c",2)
		23,24:
			for j in 5: line([-25+j*11,-64,-25+j*11,-57],"#62214d64",3)
		25,53:
			oval(-23,13,13,5,"#ffffffe3",0,-.31)
		26:
			oval(-27,-14,7,17,"#ffffff94")
		27:
			for j in 6: oval(-45+j*18,1,4,4,"#286284")
		28:
			for x in [-55,55]: oval(x,67,6,6,W)
		29,35,48,78:
			line([-47,-47,-47,47],"#3c213839",5)
		30,38,75:
			line([-31,-51,-14,-51],"#ffffffae",4)
		31,34,41:
			for j in 12: line([-34+j*6,48,-34+j*6,57],K,j%3+1)
		32:
			oval(21,17,14,8,B,2)
			star(21,17,6,W,5,.55,0)
		33:
			for j in 3: line([-44+j*7,-12,-44+j*7,3],K,3)
		36:
			for x in [-26,26]: line([x,-15,x-4*sign(x),41],"#ffbd67",5)
		37:
			for j in 3: oval(-52+j*53,-6,18,5,"#fe5352",2)
		39:
			line([-45,22,45,22],"#bd5a19",5)
		42,45,46,47:
			for x in [-1,1]: line([x*42,10,x*42,26],"#ffffff82",5)
		43,71:
			if !extra: line([-12,16,0,21,12,16],K,3)
		44:
			for y in [-19,19]: line([-80,y,80,y],"#ffffff62",2)
		49,56:
			for x in [-1,1]: line([x*72,49,x*103,84],K,5)
		51,64:
			oval(-24,-30,13,4,"#ffffffac",0,.16)
		52:
			oval(0,-86,8,9,Y,3)
		54:
			oval(-27,-32,14,7,"#ffffffbb",0,-.58)
		57:
			for x in [-32,31]: line([x-15,-18,x-15,12],"#ffffff80",5)
		58,61:
			oval(0,12,9,15,"#fffab8")
		59:
			oval(-46,-41,6,14,"#f1c4a5")
		60:
			for x in [-6,6]: line([x-6,-111,x-6,64],W,2)
			for j in 6: line([-17,-91+j*13,5,-91+j*13],K,2)
		62:
			for x in [-58,-43,-28]: line([x,32,x+8,32],G,6)
		63,69:
			for x in [-32,3,22]: oval(x,32,4,4,"#803420")
		65,67:
			for x in [-32,32]: star(x,1,9,W,4,.3,0)
		66:
			line([-32,6,0,37,31,6],"#c9f37b",5)
		68:
			for x in [-43,43]: oval(x,12,7,7,B,3)
		70,74:
			for x in [-22,22]: oval(x,34,4,4,Y)
		72:
			for x in [-54,54]:
				for y in [-75,75]: oval(x,y,4,4,W)
		73:
			for j in [-1,0,1]: line([25+j*10,-53,25+j*9,-8],K,2)
		76:
			line([7,5,35,-27],R,9)
		77:
			for x in [-44,44]: oval(x,-31,6,6,"#1e4b55")
		79:
			for x in [-78,78]:
				for y in [-112,112]: oval(x,y,4,4,K)
		80:
			for x in [-37,0,37]: line([x-7,-19,x+7,-19],K,4)
		81:
			line([-34,6,41,6],"#c87225",4)
			line([-38,-14,-38,14],K,4)
		83:
			line([80,-8,80,18],K,6)
