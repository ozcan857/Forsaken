@tool
extends "res://Scripts/HarborSky.gd"

func guardian(x):
	var p=Vector2(x,232)
	for i in 4:
		draw_circle(p,147-i*9,[Color("134552"),Color("39767a"),Color("11313f"),Color("082130")][i])
	for i in 32:
		var a=TAU*i/32
		draw_arc(p,132,a,a+.13,5,Color("62bab1") if i%4==0 else ROCK,6)
	for side in [-1,1]:
		for i in 3:
			var path=PackedVector2Array()
			for j in 44:
				var t=j/43.0
				path.append(p+Vector2(side*(32+254*t+i*34+22*sin(t*9+i)),47+i*27+sin(t*7+i)*40+t*45))
			draw_polyline(path,DEEP,27)
			draw_polyline(path,Color("326066"),15)
			for j in range(0,44,3):draw_circle(path[j]+Vector2(0,6),3,Color("599690"))
	halo(p,112,Color("27dfbc"))
	var lid=.12+.88*smoothstep(.0,.09,absf(sin(clock*.72)))
	for i in range(-20,21):
		var h=39*lid*(1-absf(i/20.0)**1.6)
		box(x+i*4,232-h,4,2*h,Color("549d94"))
	draw_ellipse_eye(p,lid)

func draw_ellipse_eye(p,lid):
	draw_set_transform(p*size/Vector2(1152,648),0,Vector2(.42,lid)*size/Vector2(1152,648))
	draw_circle(Vector2.ZERO,37,NIGHT)
	draw_circle(Vector2(6,-15),6,PAPER)
	draw_set_transform(Vector2.ZERO,0,size/Vector2(1152,648))

func _draw():
	var cam=get_viewport().get_camera_2d()
	var scroll=0.0 if not cam or Engine.is_editor_hint() else maxf(0,cam.get_screen_center_position().x-size.x*.5)
	draw_set_transform(Vector2.ZERO,0,size/Vector2(1152,648))
	var moon=2020-scroll*.27
	sky(moon,138,365)
	sea(365,moon)
	var night=1-smoothstep(3030,4100,scroll)
	box(0,0,1152,545,Color(NIGHT,night*.95))
	for i in 6:
		var x=90+i*558-scroll*.38
		if x< -360 or x>1550:continue
		draw_arc(Vector2(x,270),279,PI,TAU,48,Color("102f40"),32)
		box(x-305,0,52,480,Color("102f40"))
		box(x-311,246,64,22,Color("193848"))
		for j in 3:
			var u=x+80+j*18
			poly([Vector2(u,0),Vector2(u+54,0),Vector2(u-58,450),Vector2(u-203,450)],Color("52cfcb0b"))
		halo(Vector2(x,230),274,Color("165965"))
	if scroll>90 and scroll<3050:
		guardian(1520-scroll*.66)
	box(0,0,1152,536,Color(NIGHT,.42*night))
	haze(420,.72)
