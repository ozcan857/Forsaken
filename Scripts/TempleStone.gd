@tool
extends Node2D

static func blocks(canvas:CanvasItem,x:int,y:int,w:int):
	var deep=Color("081e2b")
	canvas.draw_rect(Rect2(x,y,w,720-y),deep)
	for row in range(0,18):
		var top=y+22+row*24
		if top>655: break
		for col in range(-1,w/64):
			var u=x+col*64+32*(row%2)
			var a=maxi(x,u)
			var b=mini(x+w,u+64)
			if b<=a:continue
			var shade=Color("29505b").darkened(.08*(absi(col*7+row*13)%4)+minf(.49,row*.045))
			canvas.draw_rect(Rect2(a+1,top,b-a-2,22),shade)
			canvas.draw_rect(Rect2(a+1,top,b-a-3,2),shade.lightened(.08))
	for i in range(x,x+w,64):
		canvas.draw_rect(Rect2(i+1,y,62,15),Color("548080"))
		canvas.draw_rect(Rect2(i+1,y,62,4),Color("c2d8ae"))
		canvas.draw_rect(Rect2(i+3,y+16,58,3),Color("ae8253"))
	for u in [x+5,x+w-24]:
		canvas.draw_rect(Rect2(u,y+18,19,624-y),deep)
		canvas.draw_rect(Rect2(u+3,y+20,13,624-y),Color("335660"))
		for j in range(0,4):
			canvas.draw_rect(Rect2(u+6,y+25+j*10,7,5),Color("cea864"))
	if w<=256:
		var c=Vector2(x+w*.5,y+52)
		for side in [-1,1]:
			canvas.draw_line(c+Vector2(0,-17),c+Vector2(side*16,0),Color("61cabc"),3)
			canvas.draw_line(c+Vector2(0,17),c+Vector2(side*16,0),Color("61cabc"),3)
		canvas.draw_circle(c,5,Color("adffeb"))
	canvas.draw_rect(Rect2(x,536,w,155),Color("0320308f"))
	canvas.draw_rect(Rect2(x,536,w,3),Color("6ccec885"))

func _draw():
	for slab in [[-128,448,704],[1344,384,640],[2112,320,256],[2496,320,576],[4160,448,640]]:
		blocks(self,slab[0],slab[1],slab[2])
	for pad in [[320,448],[2850,320]]:
		var lit=get_node("../Foreshore").first if pad[0]==320 else get_node("../Foreshore").second
		draw_rect(Rect2(pad[0],pad[1],184,7),Color("8dffe8") if lit else Color("ffce79"))
