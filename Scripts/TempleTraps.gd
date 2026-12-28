@tool
extends Node2D

const DARK=Color("0a1c29")
const BRONZE=Color("b78047")
const ALERT=Color("ff7146")
const SAFE=Color("75e2c8")
const RAM_X=4560
const SPEAR_X=1664
var time:=0.0
var spear_height:=0.0
var bottom:=168.0
var warning:=false
var charging:=false
@onready var player=get_node("../Player")

func _physics_process(delta):
	if Engine.is_editor_hint():return
	time+=delta
	var phase=fmod(time+.32,3.1)
	charging=phase>1.0 and phase<1.65
	spear_height=100*(smoothstep(1.65,1.8,phase)-smoothstep(2.66,3.05,phase))
	var cycle=fmod(time+.9,3.45)
	warning=cycle>1.15 and cycle<1.88
	bottom=168+280*(smoothstep(1.88,2.1,cycle)-smoothstep(2.85,3.45,cycle))
	queue_redraw()
	if not player.movement_enabled:return
	var p=player.position
	# Slightly inset relative to the sprite and tooth tips.
	if spear_height>10 and absf(p.x-SPEAR_X)<74 and p.y>394-spear_height and p.y<442:
		strike(Vector2(p.x,384))
	elif absf(p.x-RAM_X)<91 and p.y-60<bottom-7 and p.y<506:
		strike(Vector2(p.x,448))

func strike(p):
	get_node("/root/AudioManager").death_sfx.play()
	player.death_particles.emitting=true
	player.death_tween(&"trap",p)

func block(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

func _draw():
	for p in [$Ledge0.position,$Ledge1.position]:
		var x=p.x
		var y=p.y
		for u in [x-55,x+55]:
			block(u,0,3,y,Color("33525c"))
			block(u-4,y-5,11,11,BRONZE)
		block(x-64,y,128,23,DARK)
		block(x-64,y,128,4,Color("f4dc9f"))
		block(x-60,y+5,120,11,Color("457074"))
		for j in 5:block(x-51+j*24,y+9,6,3,BRONZE)
	var signal_color=ALERT if charging or spear_height>5 else SAFE
	block(SPEAR_X-67,384,134,18,DARK)
	for i in 6:
		var x=SPEAR_X-55+i*22
		block(x-8,389,16,4,signal_color)
		if spear_height>0:
			var tip=384-spear_height
			block(x-5,tip+16,10,maxf(0,spear_height-16),BRONZE)
			draw_colored_polygon([Vector2(x-10,minf(384,tip+30)),Vector2(x,tip),Vector2(x+10,minf(384,tip+30))],Color("ffbd88"))
			draw_line(Vector2(x,tip),Vector2(x,384),ALERT,3)
		elif charging:
			draw_polyline([Vector2(x-6,379),Vector2(x,371),Vector2(x+6,379)],ALERT,3)
	var c=ALERT if warning or bottom>305 else SAFE
	block(RAM_X-78,448,156,14,DARK)
	block(RAM_X-75,450,150,4,c)
	for x in [RAM_X-56,RAM_X+44]:
		block(x,0,12,bottom-81,Color("375560"))
		block(x+2,0,3,bottom-81,BRONZE)
	block(RAM_X-78,bottom-105,156,85,DARK)
	block(RAM_X-73,bottom-99,146,72,Color("32525e"))
	for j in range(7):
		var x=RAM_X-66+j*22
		draw_colored_polygon([Vector2(x-11,bottom-23),Vector2(x,bottom),Vector2(x+11,bottom-23)],Color("d8ba89"))
	for j in [-1,1]:
		block(RAM_X+54*j-7,bottom-96,14,68,BRONZE)
		draw_line(Vector2(RAM_X+22*j,bottom-74),Vector2(RAM_X,bottom-51),c,6)
	if warning:
		for i in 2:
			var x=RAM_X-74+i*148
			draw_dashed_line(Vector2(x,bottom),Vector2(x,448),Color("ff976674"),3,11)
