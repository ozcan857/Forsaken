@tool
extends Control

const SKY = preload("res://Assets/Forsaken/harbor.png")
const COIN = preload("res://Assets/Forsaken/coin.png")
const SHIP = preload("res://Assets/Forsaken/boat.png")
const AARON = preload("res://Assets/Spritesheet/aaron_sheet.png")
const TILES = preload("res://Assets/Forsaken/coast_tileset.png")

const INK = Color("0c212d")
const SUN = Color("ffce79")
const PAPER = Color("fff0c9")
var clock := 0.0
var beacons := -1


func _process(delta):
	if not Engine.is_editor_hint():
		clock += delta
		queue_redraw()

func box(x,y,w,h,c):
	draw_rect(Rect2(round(x),round(y),w,h),c)

func line(a,b,c,width=2):
	draw_line(a,b,c,width)

func halo(p:Vector2,r:float,shade:Color):
	for i in range(16,0,-1):
		draw_circle(p,r*i/16.0,Color(shade,0.028))

func rope(a:Vector2,b:Vector2,sag:float):
	var prev := a
	for i in range(1,21):
		var t := i/20.0
		var v := a.lerp(b,t)+Vector2.DOWN*4*t*(1-t)*sag
		line(prev,v,INK,7)
		line(prev,v,Color("a07850"),3)
		prev=v

func pier(x:int,y:int):
	for i in range(6):
		var px=x+i*108
		if i%2==0:
			line(Vector2(px+14,y+100),Vector2(px+117,y+16),Color("352929"),18)
			box(px+4,y+7,28,243,Color("38282a"))
			box(px+8,y+7,18,243,Color("664b3e"))
			for j in 3:
				box(px+2,y+48+j*71,32,6,Color("293039"))
		draw_texture_rect_region(TILES,Rect2(px,y,110,110),Rect2(128,0,64,64))
	for i in [0,2,4]:
		var px=x+17+i*108
		box(px-13,y-34,26,57,Color("38282a"))
		box(px-10,y-32,17,52,Color("71503c"))
		box(px-12,y-34,23,5,Color("b18258"))
		for j in 3: box(px-15,y-21+j*5,30,3,Color("c3925a"))
		if i>0: rope(Vector2(px-216,y-15),Vector2(px,y-15),38)

func lantern(x,y):
	box(x-6,y-210,13,220,INK)
	box(x-2,y-208,8,212,Color("69443b"))
	line(Vector2(x,y-163),Vector2(x+43,y-200),INK,9)
	box(x-12,y-205,80,10,INK)
	box(x-11,y-205,78,3,Color("996947"))
	for j in 3: box(x-9,y-196+j*5,19,3,Color("a58157"))
	var p=Vector2(x+54+sin(clock*1.4)*3,y-146)
	line(Vector2(x+54,y-200),p,INK,3)
	halo(p,86+sin(clock*2)*4,Color("ff952b"))
	draw_rect(Rect2(p-Vector2(13,19),Vector2(26,38)),INK)
	draw_rect(Rect2(p-Vector2(9,14),Vector2(18,26)),Color("ef9137"))
	draw_rect(Rect2(p-Vector2(5,9),Vector2(10,20)),Color("fff2a6"))
	line(p+Vector2(-16,-18),p+Vector2(16,-18),INK,6)
	for i in 8:
		var t=fmod(clock*0.3+i*.123,1.0)
		draw_circle(p+Vector2(18*sin(t*7+i*2),-72*t),1.6,Color(SUN,1-t))

func _draw():
	var t=clock
	draw_texture_rect(SKY,Rect2(-40,-4,1232,692),false)
	var moon=Vector2(836,164)
	halo(moon,169,Color("ffc381"))
	draw_circle(moon,68,Color("ffdfa2"))
	for i in 17:
		var x=fmod(i*137+t*4,1460)-210
		box(x,130+i*9,80+i*8,4+i%4,Color("514b5838"))
	for i in 6:
		var p=Vector2(655+i*32,165+sin(i*3.5)*26+cos(t+i)*3)
		var flap=sin(t*2.1+i)*4
		line(p-Vector2(8,5+flap),p,INK,3)
		line(p,p+Vector2(8,-5-flap),INK,3)
	# Flooded ruins on the horizon.
	for i in 9:
		var h=[30,58,74,113,94,57,75,49,26][i]
		var x=912+i*22
		box(x,365-h,23,h,Color("203745"))
		box(x-3,362-h,29,6,Color("203745"))
		box(x+6,382-h,5,12,Color("50716f"))
	for i in 85:
		var y=364+i*3.5
		var x=836+sin(i*38.3+t*.85)*(27+i*.7)
		box(x-18,y,15+int(19*(1+cos(i*31+t))),2+i%3,Color(SUN,.12+.25*abs(sin(i+t))))
		box(fmod(i*301+t*9,1200)-45,y,40+i%50,2,Color("78b4b341"))
	for i in 55:
		box(i*12,0,12,648,Color(INK,.85*(1-smoothstep(15.0,54.0,float(i)))))
	var y=435
	draw_texture_rect(SHIP,Rect2(476+sin(t*.42)*14,481+sin(t*1.24)*5,304,101),false)
	pier(794,y)
	lantern(1065,y)
	draw_set_transform(Vector2(961,y+6),0,Vector2(-1,1))
	draw_texture_rect_region(AARON,Rect2(-64,-176,128,176),Rect2(0,0,80,110))
	draw_set_transform(Vector2.ZERO)
	for i in 12:
		box(fmod(i*219+t*12,1370)-185,553+i*9,130+i*4,3,Color("67aaa851"))
	wordmark()
	if beacons>=0:
		for i in 4:
			var p=Vector2(615+i*70,342+sin(t+i)*2)
			draw_rect(Rect2(p-Vector2(4,0),Vector2(8,39)),INK)
			draw_rect(Rect2(p-Vector2(9,12),Vector2(18,23)),INK)
			if beacons & (1<<i):
				halo(p,48,SUN)
				draw_rect(Rect2(p-Vector2(6,9),Vector2(12,17)),SUN)
				draw_circle(p,4,PAPER)
				for j in 8:box(p.x+sin(j+t)*6,384+j*6,6,2,Color(SUN,.5))
	if has_node("Actions") and $Actions.visible:
		for x in [151,448]:
			box(x-4,257,8,$Actions.size.y-46,INK)
			for j in range(257,int(201+$Actions.size.y),7):
				line(Vector2(x-2,j),Vector2(x+2,j+5),Color("957655"),4)

# Hand-built block lettering. The coin is the O and the mark on the broken seal.
func wordmark():
	var letters=[
	[31,24,24,30,24,24,24],[],
	[30,19,19,30,22,19,17],[15,24,24,14,3,3,30],
	[14,27,27,31,27,27,27],[19,22,28,24,28,22,19],
	[31,24,24,30,24,24,31],[17,25,25,21,19,19,17]]
	for i in 8:
		var x=57+i*65
		if i==1:
			draw_texture_rect(COIN,Rect2(x-13,85,76,76),false)
			continue
		for j in 7:
			for k in 5:
				if letters[i][j] & (16>>k):
					box(x+k*10,91+j*11,11,14,INK)
					box(x+k*10,86+j*11,10,11,PAPER.lerp(Color("dda868"),j*j/55.0))
					if j==0: box(x+k*10,85,10,2,Color.WHITE)
