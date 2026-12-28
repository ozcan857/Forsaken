extends HSlider

const OCTOPUS = preload("res://Assets/Spritesheet/octopus_sheet.png")
const HALF = 36
const FOAM = Color("9bf3ed")
var clock := 0.0
var swimming := 0.0
var previous := 0.0
var facing := 1
var bubbles: Array[Vector3] = []

func _ready():
	# Keep Godot's pointer capture, keyboard navigation and hit area.
	var blank := ImageTexture.create_from_image(Image.create_empty(2*HALF, 56, false, Image.FORMAT_RGBA8))
	for key in ["grabber", "grabber_highlight", "grabber_disabled"]:
		add_theme_icon_override(key, blank)
	for key in ["slider", "grabber_area", "grabber_area_highlight", "focus"]:
		add_theme_stylebox_override(key, StyleBoxEmpty.new())
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	scrollable=false
	step=1
	value=GameManager.volume
	previous=value
	value_changed.connect(moved)

func moved(level:float):
	facing=1 if level>previous else -1
	swimming=.28
	if bubbles.size()<12:
		bubbles.append(Vector3(HALF+(size.x-2*HALF)*previous/100.0,51,1))
	previous=level

func _process(delta):
	clock+=delta
	swimming=maxf(0,swimming-delta)
	for i in range(bubbles.size()-1,-1,-1):
		bubbles[i].y-=delta*42
		bubbles[i].z-=delta*1.6
		if bubbles[i].z<=0:bubbles.remove_at(i)
	queue_redraw()

func _draw():
	var span=size.x-2*HALF
	var fill=roundi(span*ratio)
	var edge=Color("ffc675") if has_focus() else Color("987556")
	draw_rect(Rect2(HALF-5,29,span+10,31),Color("081a26"))
	draw_rect(Rect2(HALF-4,28,span+8,29),edge,false,2)
	for i in range(0,fill,3):
		var height=17+roundi(2*sin(i*.1-clock*3)+sin(i*.18+clock*2))
		var w=mini(3,fill-i)
		draw_rect(Rect2(HALF+i,53-height,w,height),Color("168bc6"))
		draw_rect(Rect2(HALF+i,49,w,4),Color("126199"))
		draw_rect(Rect2(HALF+i,53-height,w,3),FOAM)
	for i in range(1,10):
		var x=HALF+span*i/10
		draw_line(Vector2(x,58),Vector2(x,64 if i==5 else 61),edge,2)
	for b in bubbles:
		draw_circle(Vector2(b.x,b.y),3*b.z+1,Color(FOAM,b.z),false,1.4,true)
	var frame=1+int(clock*12)%3 if swimming>0 else 0
	var center=Vector2(HALF+fill,29+roundi(1.5*sin(clock*3)))
	draw_set_transform(center,0,Vector2(facing,1))
	draw_texture_rect_region(OCTOPUS,Rect2(-40,-28,80,56),Rect2(frame*80,0,80,56))
	draw_set_transform(Vector2.ZERO)
