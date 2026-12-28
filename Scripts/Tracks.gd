@tool
extends Node2D

func _draw():
	# Wet rock fades into deep water below the tide line.
	for ledge in [[704,448,576],[2176,448,704],[3456,448,576],[4160,384,448]]:
		for y in range(ledge[1]+19,650,8):
			var depth=clampf((y-455)/180.0,0,1)
			draw_rect(Rect2(ledge[0],y,ledge[2],8),Color(Color("042037"),.15+.62*depth))
		for i in range(0,ledge[2],32):
			var x=ledge[0]+i
			draw_rect(Rect2(x,536+sin(x)*3,32,3),Color("72b8ba47"))
	for path in [[220,6,448],[751,6,448],[1135,3,448],[2184,4,448],[2693,5,448],[3490,6,448],[3890,4,448],[4192,6,384]]:
		for i in path[1]:
			var p=Vector2(path[0]+i*34,path[2]+7+5*(i%2))
			draw_set_transform(p,PI/2+(i%2-.5)*.35,Vector2(.49 if i%2 else -.49,.50))
			for n in 2:
				var c=Color("191f28") if n==0 else Color("ebce92")
				var d=2 if n==0 else 0
				draw_circle(Vector2(1,11+d),6,c)
				draw_circle(Vector2(0,-5+d),9,c)
				draw_line(Vector2(4,9+d),Vector2(5,-4+d),c,5)
				for j in 4:draw_circle(Vector2(-7+j*5,-18+j*j*.42+d),3-j*.31,c)
	draw_set_transform(Vector2.ZERO)
