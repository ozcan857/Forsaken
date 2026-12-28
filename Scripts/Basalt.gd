@tool
extends Node2D

func _draw():
	for cliff in [[0,448,512],[960,384,576],[1664,320,192],[2880,320,192],[3200,256,192],[3520,320,192],[4224,384,896]]:
		var x=cliff[0]
		var y=cliff[1]
		var w=cliff[2]
		for j in range(y+12,650,7):
			draw_rect(Rect2(x,j,w,7),Color(Color("04182d"),minf(.88,.24+(j-y)*.0025)))
		for j in range(0,w,32):
			var n=x+j
			draw_rect(Rect2(n,535+sin(n)*3,32,4),Color("77d6d777"))
			for k in 3:
				var length=8+int(abs(sin(n+k*26))*37)
				draw_rect(Rect2(n+4+k*6,y+10,4,length),Color("386369aa"))
				draw_rect(Rect2(n+4+k*6,y+10+length,4,3),Color("79d2b983"))
