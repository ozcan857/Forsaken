@tool
extends "res://Scripts/HarborSky.gd"

func cliff(x,y,w,h,c):
	var points=PackedVector2Array([Vector2(x,y),Vector2(x+w*.14,y-h*.57),Vector2(x+w*.38,y-h),Vector2(x+w*.53,y-h*.92),Vector2(x+w*.66,y-h*.49),Vector2(x+w*.82,y-h*.35),Vector2(x+w,y)])
	draw_colored_polygon(points,c)
	poly([points[1],points[2],points[3],Vector2(x+w*.32,y-h*.66),Vector2(x+w*.29,y-h*.41)],c.lightened(.065))
	for j in 8:
		box(x+w*.16+sin(j)*20,y+j*6,w*.64,4,Color(c,.46-j*.05))

func _draw():
	var cam=get_viewport().get_camera_2d()
	var scroll=0.0 if not cam or Engine.is_editor_hint() else cam.get_screen_center_position().x-size.x*.5
	draw_set_transform(Vector2.ZERO,0,size/Vector2(1152,648))
	var moon=770-scroll*.12
	sky(moon,135,336)
	sea(336,moon)
	box(0,0,1152,648,Color("12304842"))
	for i in 14:
		cliff(i*190-180-scroll*.23,342,220+i%3*64,101+(i*83)%149,Color("1b3949"))
	haze(265,1.5)
	var gate=1920-scroll*.35
	for i in range(-3,4):
		var x=gate+i*95
		var h=184-abs(i)*32
		pillar(x-19,353,38,h,DEEP)
		box(x-3,369-h,6,19,Color("65cabe"))
		box(x-46,350-h,92,10,ROCK)
		for j in 6:box(x-23+sin(j+clock)*7,360+j*8,42,4,Color(DEEP,.5))
	for i in 7:box(gate-107+12*i,170-10*i,214-24*i,11,DEEP)
	halo(Vector2(gate,144),84,Color("48dfd1"))
	dot(gate,144,11,Color("84f4da"))
	box(gate-2,134,4,20,INK)
	for i in [0,1,4,6,9,10,13]:
		cliff(i*252-165-scroll*.59,391,212,132+(i*135)%218,Color("0a2232"))
	haze(360,1.35)
	for i in 110:
		var x=fposmod(i*473-clock*86-scroll*.65,1180)
		var y=fposmod(i*157+clock*290,520)
		line(Vector2(x,y),Vector2(x-4,y+14),Color("bfebef22"),1)
