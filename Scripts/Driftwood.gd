@tool
extends Button

func _ready():
	flat=true
	for state in ["normal","hover","pressed","hover_pressed","focus","disabled"]:
		add_theme_stylebox_override(state,StyleBoxEmpty.new())
		add_theme_color_override("font_"+state+"_color",Color.TRANSPARENT)
	add_theme_color_override("font_color",Color.TRANSPARENT)
	add_theme_font_size_override("font_size",22)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	mouse_entered.connect(grab_focus)
	mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND

func _draw():
	var focused=has_focus() or (Engine.is_editor_hint() and name=="Play")
	var w=size.x
	var h=size.y
	var fg=Color("ffecbc") if focused else Color("e4d7bc")
	var a=Color("915433") if focused else Color("503b35")
	var b=Color("c98748") if focused else Color("80604a")
	var edge=Color("f7c06a") if focused else Color("aa7652")
	var poly=PackedVector2Array([Vector2(0,5),Vector2(w-18,1),Vector2(w,h*.5),Vector2(w-20,h-2),Vector2(4,h),Vector2(8,h*.7),Vector2(0,h*.61),Vector2(5,h*.54)])
	draw_set_transform(Vector2(0,4))
	draw_colored_polygon(poly,Color("081925"))
	draw_set_transform(Vector2(0,2 if button_pressed else 0))
	draw_colored_polygon(poly,a)
	draw_line(poly[0],poly[1],edge,3)
	draw_line(poly[1],poly[2],b,3)
	for i in 14:
		var x=fmod(89*i+position.y, w-80)+15
		var y=9+int(13*i+position.y)%int(h-15)
		draw_line(Vector2(x,y),Vector2(x+11+i*3,y-1),Color(b,.39),2)
	for x in [26,w-35]:
		draw_circle(Vector2(x,h/2+1),5,Color("2c2023"))
		draw_circle(Vector2(x-1,h/2-1),3,edge)
	if focused:
		draw_colored_polygon([Vector2(-23,h/2-9),Vector2(-10,h/2),Vector2(-23,h/2+9)],Color("ffd16f"))
	var font=get_theme_font("font")
	var y=h*.5+8
	draw_string(font,Vector2(0,y+2),tr(text),HORIZONTAL_ALIGNMENT_CENTER,w-4,22,Color("1d1d26"))
	draw_string(font,Vector2(0,y),tr(text),HORIZONTAL_ALIGNMENT_CENTER,w-4,22,fg)
