@tool
extends "res://Scripts/HarborWalk.gd"

const AQUA=Color("83f3db")
var called := false

func _process(delta):
	if Engine.is_editor_hint():return
	clock+=delta
	queue_redraw()
	var x=player.position.x
	if not called and x>1260:
		called=true
		bell.volume_db=-16
		bell.play()
	if not saved and x>=2510 and player.movement_enabled and player.position.y<400:
		saved=true
		get_node("../Level/SpawnPoint").position=Vector2(2610,381)
		warning_time=2.1
		bell.volume_db=-7
		bell.play()
	if x>4190 and not noticed:
		noticed=true
		get_node("/root/AudioManager").fx("swish")
	if was_disabled and player.movement_enabled:
		player.get_node("Camera2D").reset_smoothing()
	was_disabled=not player.movement_enabled
	warning_time=maxf(0,warning_time-delta)
	var info=""
	if warning_time>0:
		info=tr("Kayıt noktası   ·   Kayıp gemi")
	elif x<690 and clock<7:
		info=tr("Sal yükselirken karşıya atla.")
	elif x>1320 and x<2480:
		info=tr("Güverte boş… Çanı kim çalıyor?")
	elif x>4070 and x<4850:
		info=tr("Kayadaki iz, sikkelerin üzerindekiyle aynı.")
	elif x>=4850:
		info=tr("Batık Tapınak   →")
	message.text=info if player.movement_enabled else ""

func shipwreck():
	var dark=Color("261e25")
	var oak=Color("643f31")
	# The visible deck and the walkable planks share the same waterline.
	for i in 14:
		var inset=i*i*.88
		box(1984+inset,395+12*i,768-2*inset,13,dark)
		box(1986+inset,396+12*i,764-2*inset,9,oak.darkened(i*.029))
		for j in 6:
			box(2165+j*71+sin(i*9+j)*15,398+12*i,24,2,Color("a770494d"))
	for i in 9:
		var x=2080+i*72
		box(x,435,34,33,dark)
		box(x+3,439,28,26,Color("101e29"))
		box(x-3,432,40,5,Color("ac7248"))
		if i in [2,6]:
			halo(Vector2(x+16,450),50,SUN)
			box(x+7,441,19,21,SUN)
			box(x+15,441,4,21,oak)
	for x in [2020,2175,2330,2485,2640]:
		box(x,346,10,40,oak)
		box(x-2,344,14,6,Color("c99056"))
		if x<2640:rope(Vector2(x+5,353),Vector2(x+160,353),19)
	line(Vector2(2253,384),Vector2(2198,83),dark,22)
	line(Vector2(2253,384),Vector2(2198,83),oak,13)
	line(Vector2(2032,176),Vector2(2404,106),dark,12)
	rope(Vector2(2200,96),Vector2(1989,380),16)
	rope(Vector2(2200,96),Vector2(2599,380),45)
	for i in 22:
		var x=2046+i*16
		var top=179-i*3
		var length=98+sin(i*.34)*22-(i*39)%28
		if i in [4,5,13,14,15]:length=18
		var sway=sin(clock*2+i*.13)*7
		draw_colored_polygon([Vector2(x,top),Vector2(x+17,top-3),Vector2(x+16+sway,top+length),Vector2(x+sway,top+length+9)],Color("8c8170").darkened(.035*(i%4)))
	for i in 14:box(2198-i*7,84+sin(i*.54+clock*4)*5,8,26-i,Color("a64036"))
	# Bronze ship's bell
	var b=2555
	box(b+25,227,12,161,dark)
	box(b-32,228,73,12,oak)
	line(Vector2(b,236),Vector2(b,260),dark,5)
	if saved:halo(Vector2(b,273),110,SUN)
	draw_set_transform(Vector2(b,251),sin(clock*6)*(.21 if warning_time>0 else .045))
	for i in 9:
		var w=11+i*i*.14
		box(-w,i*4,w*2,5,Color("f9bd56") if saved else Color("b48146"))
		box(-w+4,i*4,5,4,Color("ffdb87"))
	box(-25,33,50,6,SUN)
	draw_circle(Vector2(0,42),6,Color("c58645"))
	draw_set_transform(Vector2.ZERO)

func carving():
	var pos=Vector2(4770,260)
	draw_colored_polygon([pos+Vector2(-113,126),pos+Vector2(-98,-31),pos+Vector2(-59,-93),pos+Vector2(30,-112),pos+Vector2(92,-56),pos+Vector2(113,126)],Color("142b37"))
	for i in 18:
		var a=TAU*i/18
		draw_arc(pos,85,a,a+.26,7,Color("416069"),5)
	if noticed:halo(pos,130,AQUA)
	draw_texture_rect(COIN,Rect2(pos-Vector2(73,73),Vector2(146,146)),false,Color(.5,1.57,2.7) if noticed else Color(.24,.51,.88))

func _draw():
	lantern(53,448)
	shipwreck()
	carving()
	for i in 160:
		var x=32*i
		var y=534+sin(clock*2+i*.5)*3
		box(x,y,34,4,Color("94dbd0"))
		box(x,y+4,34,7,Color("245675"))
		for j in 3:box(x+sin(clock+i+j)*11,y+23+28*j+sin(i*j)*9,7+(i*17+j*13)%28,2,Color("62d9db62"))
