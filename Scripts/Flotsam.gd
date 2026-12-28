@tool
extends AnimatableBody2D

@export var phase := 0.0
var elapsed := 0.0
@onready var base_y := position.y

func _physics_process(delta):
	if Engine.is_editor_hint(): return
	elapsed += delta
	position.y = base_y + 34*sin(elapsed*1.65 + phase)
	queue_redraw()

func _draw():
	# Lashed pontoons extend below the waterline even at the crest.
	var water = 536-position.y
	for x in [-68,67]:
		draw_line(Vector2(x,20),Vector2(-x,102),Color("332934"),10)
		draw_line(Vector2(x,20),Vector2(-x,102),Color("76533e"),4)
	for x in [-68,67]:
		draw_rect(Rect2(x-17,24,34,water-21),Color("231f2a"))
		draw_rect(Rect2(x-13,24,24,water-24),Color("593c32"))
		draw_rect(Rect2(x-10,24,6,water-24),Color("9d6c49"))
		for j in range(32,int(water),28):
			draw_rect(Rect2(x-18,j,36,6),Color("1d3442"))
			draw_rect(Rect2(x-15,j,22,2),Color("678484"))
		for i in 6:
			var t=fposmod(elapsed*2+i*.17,1.0)
			draw_rect(Rect2(x-31+i*12,water-4-14*sin(PI*t),6,4),Color("acf5ee"))
		draw_rect(Rect2(x-27,water-2,54,6),Color("b7e3e8"))
	for i in 3:
		var y = 9*i
		draw_rect(Rect2(-96,y,192,9),Color("271e25"))
		draw_rect(Rect2(-94,y,188,6),Color("82513a").darkened(i*.16))
		draw_rect(Rect2(-94,y,188,2),Color("ffcd75").darkened(i*.28))
	for x in [-79,56]:
		for i in 4:
			draw_rect(Rect2(x+i*5,-2,3,31),Color("bf8858"))
		draw_rect(Rect2(x+2,9,14,8),Color("8cfff2"))
		draw_line(Vector2(x+9,28),Vector2(x+10+6*sin(elapsed*3),60),Color("243441"),4)
