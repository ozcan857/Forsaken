@tool
extends "res://Scripts/Quay.gd"
const NIGHT=Color("061624")
const DEEP=Color("0c2938")
const FOG=Color("99beb8")
const GLINT=Color("ffd694")
const ROCK=Color("24505a")



func dot(x,y,rad,c):
	draw_circle(Vector2(x,y),rad,c)

func poly(points,c):
	draw_colored_polygon(PackedVector2Array(points),c)

func sky(x,y,h):
	draw_texture_rect(SKY,Rect2(-100,h-450,1440,810),false,Color("c8dfe5"))
	for i in 32:
		box(0,i*14,1152,14,Color(NIGHT,.69*(1-i/32.0)))
	for i in 60:
		dot((i*371)%1152,(i*193)%222,1+(i%2),Color(PAPER,.16+.1*sin(i+clock)))
	halo(Vector2(x,y),194,GLINT)
	dot(x,y,70,GLINT)
	for i in 14:
		var u=fmod(i*341+clock*9,1560)-300
		box(u,95+i*17,170+(i*47)%226,5+i%7,Color("21384840"))
	for i in range(3):
		var col=Color("2d5260").lerp(DEEP,i*.35)
		for j in range(106):
			var u=j*12-36+i*21
			var v=23+i*6+14*sin(j*.12+i*5)+13*sin(j*.29+i)+9*sin(j*.043+i*2)
			box(u,h-v,14,v+5,col)

func haze(y,amount=1.0):
	for i in 22:
		var x=fmod(i*233+clock*(6+i%5*4),1710)-530
		var v=y-56+i*5
		for j in 4:
			box(x+j*24,v+j*3,510-42*j,22-4*j,Color(FOG,.017*amount))

func sea(h,x):
	for i in 80:
		box(0,h+i*8,1152,9,Color("27555f").lerp(NIGHT,clampf(i*.023,0,1)))
	for i in 230:
		var y=h+fmod(i*97,650-h)
		var u=fmod(541*i+sin(clock*1.35+2*i)*14+140,1310)-100
		box(u,y,10+(i*31)%94,2+i%3,Color(FOG,.055+.07*sin(clock+i)))
	for i in 98:
		var y=h+i*3
		var u=x+sin(i*38.3+clock*.85)*(29+i*.85)
		box(u-19,y,9+int(16*(1+cos(i*31+clock))),2+i%3,Color(GLINT,.1+.29*abs(sin(i+clock))))
	for i in 33:
		box(i*38,h+sin(i+clock)*2,41,2,Color(FOG,.24))

func house(x,y,w,h,lit,c):
	box(x,y-h,w,h,c)
	var roof=y-h
	var mid=x+w*.5
	box(x+w*.7,roof-w*.35,w*.12,w*.4,c)
	poly([Vector2(x-6,roof),Vector2(mid,roof-w*.44),Vector2(x+w+6,roof)],c)
	line(Vector2(x-6,roof),Vector2(mid,roof-w*.44),c.lightened(.13),3)
	for i in range(4):
		box(x,roof+i*h/4,w,2,Color(NIGHT,.26))
	box(mid-w*.11,y-h*.56,w*.22,h*.56,NIGHT)
	for dx in [.14,.69]:
		box(x+w*dx,roof+9,w*.14,h*.28,NIGHT)
		if lit:
			box(x+w*dx+1,roof+10,w*.12,h*.25,Color("da9955"))
			box(x+w*dx+w*.06,roof+10,2,h*.25,c)
			box(x+w*dx,roof+10+h*.12,w*.14,2,c)
			halo(Vector2(x+w*dx+w*.06,roof+10+h*.12),w*.37,Color("d88028"))
	dot(mid,roof-w*.13,w*.058,NIGHT)

func coast(x,y):
	for i in 11:
		house(x+48*i,y-24,54,49+i*23%44,i==4,ROCK)
	for i in 8:
		house(x+67*i-30,y,67,37+i*19%30,i%3==0,DEEP)
	box(x-55,y,721,14,NIGHT)
	for i in 24: box(x-51+i*31,y+12,7,44,NIGHT)
	for i in [0,1,2]:
		var xx=x+70+i*121
		box(xx,y-127,5,130,NIGHT)
		rope(Vector2(xx,y-113),Vector2(xx+122,y-113),24)

func boat(x,y,k):
	var bob=sin(clock*1.7)*4
	draw_set_transform(Vector2(x,y+bob)*size/Vector2(1152,648),.018*sin(clock*1.9),Vector2(k,k)*size/Vector2(1152,648))
	draw_texture_rect(SHIP,Rect2(-96,-33,192,64),false)
	draw_set_transform(Vector2.ZERO,0,size/Vector2(1152,648))
	for i in 9:
		box(x-k*97+i*18*k,y+25*k+bob+sin(i+clock*4)*3,28*k,3,Color(FOG,.64))
	for i in 8:
		box(x-k*86+sin(clock+i)*11,y+34*k+i*6,k*(160-i*14),4,Color(NIGHT,.5-i*.05))

func pillar(x,y,w,h,c):
	box(x,y-h,w,h,c)
	box(x,y-h,w*.17,h,c.lightened(.12))
	box(x+w*.73,y-h,w*.21,h,c.darkened(.3))
	for i in range(1,9):
		box(x,y-h*i/9.0,w,3,c.darkened(.37))
	for i in 3:
		box(x-w*.1*i,y-h+i*-7,w*(1+.2*i),7,c.lightened(i*.034))
		box(x-w*.1*i,y-10+i*6,w*(1+.2*i),7,c)
	for j in 4:
		box(x+w*.15*j,y-h,3,14+int(x*j)%56,Color("49736d"))
func _draw():
	if size.x<=0 or size.y<=0:return
	var cam=get_viewport().get_camera_2d()
	var scroll=0.0
	if cam and not Engine.is_editor_hint():
		scroll=maxf(0,cam.get_screen_center_position().x-size.x*.5)
	draw_harbor(scroll)

func draw_harbor(scroll):
	draw_set_transform(Vector2.ZERO,0,size/Vector2(1152,648))
	var moon=873-scroll*.14
	sky(moon,154,333)
	sea(333,moon)
	coast(188-scroll*.47,306)
	haze(300,1.05)
	for i in 3:
		var x=687+i*302-scroll*.62
		if x < -130 or x > 1280:continue
		boat(x,385+i%2*23,.69)
		box(x+90,351,9,73,DEEP)
		rope(Vector2(x+57,385+i%2*23+sin(clock*1.7)*4),Vector2(x+94,361),12)
	var ruins=1880-scroll*.33
	for i in range(-4,5):
		var x=ruins+i*111
		if x>1275:continue
		var y=317-91+abs(i)*18
		var arch=PackedVector2Array([Vector2(x-56,340),Vector2(x-56,y),Vector2(x+56,y),Vector2(x+56,340),Vector2(x+30,340)])
		for j in 13:
			var theta=j*PI/12
			arch.append(Vector2(x+30*cos(theta),y+39-29*sin(theta)))
		arch.append(Vector2(x-30,340))
		draw_colored_polygon(arch,DEEP)
		pillar(x+34,341,25,339-y,ROCK)
		box(x-54,y,113,6,Color("48737c"))
	if ruins<1350:
		for i in 5:box(ruins-79+i*12,211-i*8,158-i*24,10,DEEP)
		for i in [-1,1]:pillar(ruins+69*i-14,345,28,122,DEEP)
		box(ruins-46,213,92,130,NIGHT)
		draw_arc(Vector2(ruins,273),44,PI,TAU,36,ROCK,6)
		for i in [-1,1]:box(ruins+43*i-3,273,6,74,ROCK)
		var eye=Vector2(ruins,248)
		var glow=smoothstep(2920,3410,scroll)
		halo(eye,48,Color("47d8c6"))
		for i in 2:draw_arc(eye+Vector2(0,14 if i==0 else -14),24,PI*1.21 if i==0 else PI*.21,PI*1.79 if i==0 else PI*.79,20,FOG,2)
		dot(ruins,248,7*glow,Color("98e8d2"))
		box(ruins-1,241,3,14,NIGHT)
		haze(337,1.4)
	haze(400,.46)
	draw_set_transform(Vector2.ZERO)
