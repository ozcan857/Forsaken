@tool
extends "res://Scripts/HarborWalk.gd"
var shore:=false
var first:=false
var second:=false
const JADE=Color("74ffdb")

func reveal(start:int,count:int):
	get_node("../SaltPrints").queue_redraw()
	bell.pitch_scale=.64 if start==1 else .84
	bell.play()
	get_node("/root/AudioManager").fx("splash")
	for i in count:
		get_node("../Column%d"%(start+i)).awaken(i*.27)

func _physics_process(_delta):
	if Engine.is_editor_hint():return
	if not player.movement_enabled:
		if second and not shore:
			second=false
			for i in range(3,6):get_node("../Column%d"%i).reset_pillar()
			get_node("../SaltPrints").queue_redraw()
		return
	if not player.is_on_floor():return
	var p=player.position
	if not shore and p.x>=4160 and p.x<4440 and absf(p.y-448)<4:
		shore=true
		get_node("../Level/SpawnPoint").position=Vector2(4270,445)
		bell.pitch_scale=1.35
		bell.play()
	if not first and p.x>=320 and p.x<=505 and absf(p.y-448)<4:
		first=true
		reveal(1,2)
	if not second and p.x>=2850 and p.x<=3035 and absf(p.y-320)<4:
		second=true
		reveal(3,3)
	if not saved and p.x>=2112 and p.x<=2368 and absf(p.y-320)<4:
		saved=true
		get_node("../Level/SpawnPoint").position=Vector2(2240,317)
		warning_time=2
		bell.pitch_scale=1.24
		bell.play()

func _process(delta):
	if Engine.is_editor_hint():return
	clock+=delta
	queue_redraw()
	if was_disabled and player.movement_enabled:
		player.get_node("Camera2D").reset_smoothing()
	was_disabled=not player.movement_enabled
	warning_time=maxf(0,warning_time-delta)
	var x=player.position.x
	var info=""
	if x<610 and not first:
		info=tr("Ahtapotun altındaki altın taşa bas.")
	elif x>850 and x<1670:
		info=tr("Mızrakları bekle ya da yukarıdan geç.")
	elif x>=1670 and x<2080:
		info=tr("O ses… Duvarların ardından geliyor.")
	elif warning_time>0 and x<2690:
		info=tr("Kayıt noktası   ·   Tapınağın kalbi")
	elif x>=2490 and x<3110 and not second:
		info=tr("Dikenlerin ardındaki taşı etkinleştir.")
	elif x>2790 and x<4040:
		info=tr("Çatlak taşlar batmadan sıçra.")
	elif x>=4040 and x<4690:
		info=tr("Pres yükselince altından koş.")
	elif x>=4690 and x<5090:
		info=tr("“Aaron… Bizi kıyıda bırakma.”")
	elif x>=5090:
		info=tr("Açık Deniz   →")
	message.text=info if player.movement_enabled else ""

func seal(x,y,active):
	var center=Vector2(x,y-119)
	var color=JADE if active else SUN
	box(x-11,y-92,22,92,Navy)
	box(x-3,y-72,6,72,color)
	halo(center,112+sin(clock*3)*7,color)
	draw_circle(center,59,Navy)
	for i in 12:
		draw_arc(center,56,TAU*i/12,TAU*i/12+.43,6,color,3)
	draw_texture_rect(COIN,Rect2(center-Vector2(46,46),Vector2(92,92)),false,Color(.42,1.6,3.1) if active else Color.WHITE)
	for i in 3:
		var v=y-36+i*9+sin(clock*4)*3
		for sign_x in [-1,1]:line(Vector2(x+sign_x*13,v),Vector2(x,v+7),color,3)

func _draw():
	seal(411,448,first)
	seal(2940,320,second)
	lantern(2186,320)
	var lamp=JADE if shore else Color("886c45")
	box(4255,421,30,27,Navy)
	box(4261,414,18,22,lamp)
	box(4257,410,26,5,Navy)
	if shore:halo(Vector2(4270,425),52,JADE)
	if saved:halo(Vector2(2240,174),145,JADE)
	dock(4928,5376,384)
	boat_end()
	for i in 170:
		var u=i*32
		var v=535+2*sin(clock*2+i*.5)
		box(u,v,33,4,Color("87dbc5"))
		for j in 3:box(u+cos(clock+i)*10,v+16+j*29+8*sin(i+j),18+i%16,2,Color("51c9c861"))

func boat_end():
	var y=475+4*sin(clock*2)
	rope(Vector2(4950,395),Vector2(5050,y+32),42)
	draw_texture_rect(SHIP,Rect2(5020,y,232,76),false)
	line(Vector2(5090,y+60),Vector2(5180,y-18),Color("ac7546"),6)
