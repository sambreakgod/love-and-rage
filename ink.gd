extends Node2D
const K="#301932"
const W="#fff9e7"
const R="#ff4355"
const Y="#ffcf32"
const G="#62df88"
const B="#53dafa"
const font=preload("res://art/TitanOne-Regular.ttf")
func v(x,y):
	return Vector2(x,y)
func line(points,c=K,s=6):
	var a=PackedVector2Array()
	for i in range(0,points.size(),2):
		a.append(v(points[i],points[i+1]))
	draw_polyline(a,Color(c),s,true)
	for p in a:
		draw_circle(p,s/2.,Color(c))
func poly(points,c,s=6,edge=K):
	var a=PackedVector2Array()
	for i in range(0,points.size(),2):
		a.append(v(points[i],points[i+1]))
	draw_colored_polygon(a,Color(c))
	if s:
		a.append(a[0])
		draw_polyline(a,Color(edge),s,true)
func oval(x,y,w,h,c,s=0,angle=0.,edge=K):
	draw_set_transform(v(x,y),angle,v(w,h)/64)
	if s:
		draw_set_transform(v(x,y),angle,v(w+s,h+s)/64)
		draw_circle(Vector2.ZERO,64,Color(edge),true,-1,true)
		draw_set_transform(v(x,y),angle,v(w,h)/64)
	draw_circle(Vector2.ZERO,64,Color(c),true,-1,true)
	draw_set_transform(Vector2.ZERO)
func box(x,y,w,h,c,r=15,s=5,d=0):
	var style=StyleBoxFlat.new()
	style.bg_color=Color(c)
	style.set_corner_radius_all(r)
	style.set_border_width_all(s)
	style.border_color=Color(K)
	if d:
		style.shadow_size=1
		style.shadow_color=Color(K)
		style.shadow_offset=v(0,d)
	draw_style_box(style,Rect2(x-w/2.,y-h/2.,w,h))
func label(t,x,y,size,c=K,s=0,d=0,angle=0.,limit=9999):
	size=int(size)
	var width=font.get_string_size(t,0,-1,size).x
	if width>limit:
		size=int(size*limit/width)
		width=font.get_string_size(t,0,-1,size).x
	draw_set_transform(v(x,y),angle)
	var p=v(-width/2,size*.34)
	if d:
		draw_string_outline(font,p+v(0,d),t,0,-1,size,s,Color(K))
	if s:
		draw_string_outline(font,p,t,0,-1,size,s,Color(K))
	draw_string(font,p,t,0,-1,size,Color(c))
	draw_set_transform(Vector2.ZERO)
func star(x,y,r,c=Y,n=5,inner=.55,s=4):
	var pts=[]
	for i in n*2:
		var p=v(0,-r).rotated(i*PI/n)*(1 if i%2==0 else inner)
		pts.append(x+p.x)
		pts.append(y+p.y)
	poly(pts,c,s)

func gnome(x,y,k):
	oval(x,y+38*k,41*k,38*k,"#2799cf",5*k)
	oval(x,y+13*k,42*k,47*k,W,5*k)
	oval(x,y-4*k,37*k,24*k,"#ffbe84",4*k)
	for side in [-1,1]:
		oval(x+side*17*k,y-6*k,4*k,7*k,K)
		oval(x+side*23*k,y+72*k,21*k,12*k,K)
	oval(x,y+6*k,14*k,11*k,"#ff8270",3*k)
	poly([x-48*k,y-22*k,x-12*k,y-92*k,x+16*k,y-65*k,x+46*k,y-22*k],R,5*k)
	box(x,y-22*k,98*k,15*k,R,6,4*k)
