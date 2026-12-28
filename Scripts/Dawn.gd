@tool
extends "res://Scripts/HarborSky.gd"

func _draw():
	var cam=get_viewport().get_camera_2d()
	var travel=0.0 if not cam or Engine.is_editor_hint() else maxf(0,cam.get_screen_center_position().x-size.x*.5)
	draw_set_transform(Vector2.ZERO,0,size/Vector2(1152,648))
	var dawn=smoothstep(4200,10400,travel)
	var moon=866-travel*.059
	sky(moon,132+dawn*107,326)
	for i in 40:
		box(0,8*i,1152,8,Color(Color("fa9674"),dawn*.58*pow(i/40.0,2)))
	sea(326,moon)
	for i in 30:box(0,326+i*7,1152,7,Color(Color("ffa768"),dawn*.26*(1-i/30.0)))
	for i in 6:
		var x=240+i*502-travel*.235
		if x< -200 or x>1350:continue
		poly([Vector2(x-159,332),Vector2(x-37,293),Vector2(x+46,302),Vector2(x+107,330)],DEEP)
		if i%2==0:
			poly([Vector2(x-22,300),Vector2(x-12,186),Vector2(x+12,186),Vector2(x+22,304)],DEEP)
			box(x-19,184,38,9,ROCK)
			box(x-14,159,28,25,NIGHT)
			poly([Vector2(x-22,160),Vector2(x,139),Vector2(x+22,160)],DEEP)
			halo(Vector2(x,171),56,SUN)
			box(x-8,164,16,16,SUN)
			var sweep=sin(clock*.7+i)*295
			if absf(sweep)>32:poly([Vector2(x,171),Vector2(x+sweep,137),Vector2(x+sweep,214)],Color("ffd79712"))
	haze(329,.92)
	for i in 3:
		var x=2850+i*209-travel*.26
		if x>1260:continue
		var y=358+i*13
		boat(x,y,.74)
		box(x-3,y-106,5,104,INK)
		poly([Vector2(x-6,y-98),Vector2(x-51,y-17),Vector2(x-6,y-17)],Color("bdb19c"))
		poly([Vector2(x+5,y-80),Vector2(x+38,y-20),Vector2(x+5,y-20)],Color("957c6d"))
	haze(410,.54)
