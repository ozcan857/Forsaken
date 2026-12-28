@tool
extends "res://Scripts/HarborWalk.gd"

const SPIKES=preload("res://Assets/Forsaken/spikes.png")
const ARM=preload("res://Assets/Forsaken/tentacle.png")
const SURFACE=536
const WRECKS=[1490,2400,6950,7480,8540]
const STOPS=[[3220,3340,448],[5710,5810,384],[9480,9570,448],[11160,11260,320]]
var checkpoint:=-1
var emerged:=false
var tide:=0.0
var arm:=0.0

func _physics_process(delta):
	if Engine.is_editor_hint():return
	tide=fmod(tide+delta,3.5)
	arm=104*(smoothstep(1.10,1.48,tide)-smoothstep(2.77,3.35,tide))
	if not player.movement_enabled:
		for boat_node in get_node("../Boats").get_children():
			if boat_node.anchor.x>get_node("../Level/SpawnPoint").position.x:boat_node.reset_boat()
		if emerged and checkpoint<3:
			for i in range(1,4):get_node("../Step%d"%i).reset_pillar()
			emerged=false
		return
	var x=player.position.x
	var y=player.position.y
	if player.canoe:
		for r in WRECKS:
			var dx=absf(x-r)
			if (dx<23 and y>441) or (dx<46 and y>463):
				hit()
				return
		if arm>18 and absf(x-7990)<43 and y>SURFACE-arm*1.18+4:hit()
		return
	if not player.is_on_floor():return
	for i in STOPS.size():
		var s=STOPS[i]
		if i>checkpoint and x>=s[0] and x<s[1]+145 and absf(y-s[2])<4:
			checkpoint=i
			get_node("../Level/SpawnPoint").position=Vector2(s[1],s[2]-3)
			warning_time=1.6
			bell.pitch_scale=.8+.12*i
			bell.play()
	if x>=9480 and not emerged:
		emerged=true
		for i in 3:get_node("../Step%d"%(i+1)).awaken(.24*i)

func hit():
	get_node("/root/AudioManager").fx("splash")
	player.death_tween(&"water",Vector2(player.position.x,543))

func _process(delta):
	if Engine.is_editor_hint():return
	clock+=delta
	queue_redraw()
	if was_disabled and player.movement_enabled:player.get_node("Camera2D").reset_smoothing()
	was_disabled=not player.movement_enabled
	warning_time=maxf(0,warning_time-delta)
	var x=player.position.x
	var info=""
	if player.canoe:
		if player.canoe.at_shore():info=tr("→ + Boşluk   Kıyıya atla")
		elif x<1170:info=tr("← →   Kürek çek     Boşluk   Zıpla")
		elif x<2650 or (x>6510 and x<7520) or (x>=8120 and x<8660):info=tr("Sivri kazıkların üzerinden atla.")
		elif x>7520 and x<8120:info=tr("Kabarcıklara dikkat. Bekle ya da zıpla.")
		else:info=tr("→   Kürek çek")
	elif warning_time>0 and x<9700:info=tr("Fener yandı. Buradan devam edeceksin.")
	elif x<640 or (x>5650 and x<6250):info=tr("İskelenin ucundan kanoya atla.")
	elif x>3830 and x<5040:info=tr("“Aaron… Işığını görebiliyoruz.”")
	elif x>=9700 and x<11000:info=tr("Çatlak taşlar batmadan sıçra.")
	elif x>=11136:info=tr("Son kapı   →")
	message.text=info if player.movement_enabled else ""

func wreck(x):
	# The same ivory spikes as the shore traps, mounted on broken piles.
	for i in [-1,0,1]:
		var u=x+i*22
		var v=486+absi(i)*6
		box(u-10,v,20,540-v,Color("211f27"))
		box(u-7,v,14,537-v,Color("694534"))
		box(u-6,v,4,533-v,Color("aa7448"))
		box(u+3,v+10,3,21,Color("402e2a"))
	box(x-37,490,74,16,Color("271f23"))
	box(x-34,493,68,8,Color("82503a"))
	for i in [-1,1]:
		box(x+26*i-3,493,6,6,Color("b19674"))
	draw_texture_rect(SPIKES,Rect2(x-34,435,68,62),false)
	for i in 5:
		box(x-43+i*16,529+3*sin(clock*3+i),20,4,Color("a7dfd5"))

func tentacle():
	var h=round(arm*1.18)
	if h>0:
		# Reveal the tip first and clip at the surface, keeping the suckers round.
		var sway=round(5*sin(clock*3)*arm/104)
		draw_set_transform(Vector2(7990+sway,SURFACE),0,Vector2(-1,1))
		draw_texture_rect_region(ARM,Rect2(-32,-h,64,h),Rect2(0,0,80,h/.8))
		draw_set_transform(Vector2.ZERO)
	for j in 9:
		var t=fposmod(clock*1.5+j*.23,1)
		var x=7990+sin(j*27+t)*44
		var y=SURFACE-58*t
		var radius=3+j%5
		draw_arc(Vector2(x,y),radius,0,TAU,12,Color("e3dbac") if tide>.52 and tide<1.45 else Color("97cfc9"),2)
		box(x-2,y-radius,3,2,PAPER)
	for i in 6:
		box(7948+i*14,532+sin(clock*4+i)*3,17,4,Color("b7e7d6"))

func _draw():
	for d in [[0,576,384],[5696,6144,384]]:dock(d[0],d[1],d[2])
	
	for i in STOPS.size():
		var s=STOPS[i]
		var u=s[1]-76
		box(u-6,s[2]-110,12,112,Color("684639"))
		box(u-17,s[2]-133,34,43,Navy)
		box(u-21,s[2]-137,42,7,Color("a26b41"))
		box(u-11,s[2]-127,22,30,Color("588183"))
		if checkpoint>=i:
			halo(Vector2(u,s[2]-114),80,SUN)
			box(u-10,s[2]-127,20,30,SUN)
			box(u-6,s[2]-122,12,21,PAPER)
	for r in WRECKS:wreck(r)
	tentacle()
	for i in range(374):
		var u=i*32
		var v=535+2*sin(clock*2+i*.5)
		box(u,v,33,4,Color("9cded2"))
		for j in 3:box(u+cos(clock+i)*10,v+16+j*29+8*sin(i+j),18+i%16,2,Color("51c9c861"))
	for j in [-1,1]:
		var x=11744+j*105
		box(x-18,121,36,200,Navy)
		for i in 7:box(x-18,135+i*26,36,4,Color("375564"))
		box(x-26,108,52,15,Color("956242"))
		box(x-23,300,46,20,Color("446772"))
	draw_arc(Vector2(11744,184),105,PI,TAU,36,Navy,27)
	halo(Vector2(11744,157),86,SUN)
	draw_texture_rect(COIN,Rect2(11708,121,72,72),false)
