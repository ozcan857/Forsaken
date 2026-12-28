@tool
extends "res://Scripts/Quay.gd"

var saved := false
var message: Label
var bell: AudioStreamPlayer
var player: CharacterBody2D
var noticed := false
var warning_time := 0.0
var was_disabled := false

const DOCKS = [[0,576,448],[1408,1664,384],[1792,2048,320],[2112,2304,256],[2432,2624,256],[3072,3328,384]]

func _ready():
	if Engine.is_editor_hint():return
	player=get_node("../Player")
	var ambience=AudioStreamPlayer.new()
	ambience.stream=get_node("/root/AudioManager").harbor.stream
	ambience.volume_db=-17
	add_child(ambience)
	ambience.play()
	bell=AudioStreamPlayer.new()
	bell.stream=preload("res://Assets/Forsaken/SFX/pier_bell.wav")
	bell.volume_db=-9
	add_child(bell)
	message=Label.new()
	message.name="ShoreHint"
	message.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	message.add_theme_font_size_override("font_size",20)
	message.add_theme_color_override("font_color",PAPER)
	message.add_theme_color_override("font_outline_color",Color("081822"))
	message.add_theme_constant_override("outline_size",6)
	get_node("../UserInterface/GameUI").add_child(message)
	message.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	message.offset_top=-65
	message.offset_bottom=-18
	message.mouse_filter=MOUSE_FILTER_IGNORE
	for enemy in get_tree().get_nodes_in_group("Enemy"):
		enemy.get_node("AnimatedSprite2D").modulate=Color(1.35,1.25,1.1)

func _process(delta):
	if Engine.is_editor_hint():return
	clock+=delta
	queue_redraw()
	var x=player.position.x
	if x>=2210 and not saved and player.movement_enabled and player.position.y<480:
		saved=true
		get_node("../Level/SpawnPoint").position=Vector2(2270,445)
		warning_time=2.6
		bell.play()
	if x>3790 and not noticed:
		noticed=true
		bell.play()
	if was_disabled and player.movement_enabled:
		player.get_node("Camera2D").reset_smoothing()
	was_disabled=not player.movement_enabled
	warning_time=maxf(0,warning_time-delta)
	var info=""
	if warning_time>0:
		info=tr("İskele feneri yandı. Buradan devam edeceksin.")
	elif x<285 and clock<6:
		info=tr("← →   Yürü      Boşluk   Zıpla")
	elif x>=285 and x<605:
		info=tr("Boşluk   Zıpla")
	elif x>=610 and x<1035 and has_node("../Octopus"):
		info=tr("J / X   Saldır veya ahtapotun üstüne atla")
	elif x>1250 and x<2100:
		info=tr("“Üç gecedir aynı sesi duyuyoruz.”")
	elif x>=3280 and x<4100:
		info=tr("“Dün gece bana adımla seslendi.”")
	elif x>=4100:
		info=tr("Kayalık Boğaz   →")
	message.text=info if player.movement_enabled else ""

func dock(x,end,y):
	for px in [x+18,end-23]:
		var side=1 if px==x+18 else -1
		line(Vector2(px,y+78),Vector2(px+side*68,y+12),Color("392e2c"),11)
		box(px-9,y-18,18,693-y,Color("241f24"))
		box(px-6,y-16,10,690-y,Color("60453a"))
		box(px-9,y-18,18,4,Color("b17b52"))
		for j in 3:box(px-11,y-12+4*j,22,2,Color("ce9a60"))
	if x==0:
		for px in [36,219,402]:
			box(px,y,14,679-y,Color("443234"))
			box(px,y,5,679-y,Color("775742"))
		lantern(49,448)
	if y==256: return
	for j in 2:
		line(Vector2(x+20,y+30+j*5),Vector2(end-23,y+30+j*5),Navy,3)

const Navy = Color("10252f")
func beacon():
	var x=2346
	box(x-8,332,16,118,Color("44312b"))
	box(x-6,332,5,112,Color("916347"))
	for i in 4:box(x-11,374+i*6,22,3,Color("bf9663"))
	box(x-18,306,36,46,Navy)
	box(x-13,311,26,34,Color("434e50"))
	if saved:
		halo(Vector2(x,326),115+4*sin(clock*3),SUN)
		box(x-13,311,26,34,Color("dd8835"))
		box(x-8,315,16,26,Color("fff7ab"))
	draw_colored_polygon([Vector2(x-25,307),Vector2(x,286),Vector2(x+25,307)],Color("9c4333"))
	box(x-24,306,48,4,Navy)

func notice(x,y):
	box(x-5,y-78,10,80,Color("372c29"))
	box(x-3,y-77,4,77,Color("865637"))
	box(x-23,y-72,46,39,Color("422e28"))
	box(x-20,y-69,40,33,Color("82533b"))
	box(x-13,y-73,26,35,Color("d4b884"))
	box(x-2,y-71,5,4,Navy)
	for i in 4:
		box(x-9,y-63+i*5,17-(i%3)*3,2,Color("82533b"))
	box(x+5,y-47,6,6,Color("93352a"))

func _draw():
	notice(1530,384)
	notice(3520,448)
	for d in DOCKS:
		dock(d[0],d[1],d[2])
	beacon()
	lantern(4325,384)
	halo(Vector2(4496,331),98,Color("62ebd1"))
	for i in 148:
		var x=32*i
		var v=535+sin(clock*2+i*.58)*2.5
		box(x,v,34,3,Color("9ccfc6"))
		box(x,v+3,34,5,Color("316672"))
		for j in 3:
			box(x+cos(clock+i+j)*13,v+17+27*j+sin(i*19+j)*10,8+(i*37+j*19)%33,2,Color("80c5c246"))
	# Mooring ropes and torn fishing nets hang below the top route.
	for base in [1408,3072]:
		for i in 9:
			var x=base+22+i*25
			line(Vector2(x,405),Vector2(x+23,456+sin(i*.9)*22),Color("977c5477"),2)
			line(Vector2(x+27,405),Vector2(x-9,458+sin(i*.9)*22),Color("977c5477"),2)
