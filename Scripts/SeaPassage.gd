extends Control

const VIEW=Vector2(1152,648)
const CUT=6.1
const END=13.2
const CUES=[
	[.53,3.12,"“Aaron… Bizi kıyıda bırakma.”","“Aaron… Don’t leave us on the shore.”"],
	[3.43,5.84,"Su, ardımdaki izleri sildi.","The water washed away the tracks behind me."],
	[6.86,9.51,"İskelede tek bir kano kalmıştı.","Only one canoe remained at the pier."],
	[9.78,12.21,"Sesler artık açık denizden geliyordu.","Now the voices came from the open sea."]
]

class Flight:
	extends "res://Scripts/Homecoming.gd"
	func _ready():pass
	func _process(_delta):pass

	func _draw():
		var pan=clock*44
		var moon=905-pan*.29
		sky(moon,135,333)
		sea(333,moon)
		haze(313,1.4)
		# The last vault opens onto the sea. Follow the runner past the columns.
		for i in 3:
			var x=-115+398*i-pan*.64
			draw_arc(Vector2(x+199,239),198,PI,TAU,56,DEEP,43)
			draw_arc(Vector2(x+199,239),185,PI,TAU,56,ROCK,5)
			pillar(x-39,525,78,273,Color("1a3b4b"))
			for j in 3:
				var u=x+155+j*19
				poly([Vector2(u,61),Vector2(u+41,64),Vector2(u-56,465),Vector2(u-198,465)],Color("71d9d90b"))
		pillar(1040-pan*.64,524,78,274,DEEP)
		haze(359,.92)
		var x=156+clock*196
		for i in 12:
			var u=i*128-pan
			var y=456-clampi(i-3,0,5)*16
			box(u,y,129,266,DEEP)
			for row in 9:
				for j in 2:
					box(u+j*64+1,y+20+row*25,62,23,ROCK.darkened(.13+row*.06))
			box(u,y,127,16,Color("52777b"))
			box(u,y,126,4,Color("bccea1"))
			box(u,y+16,126,3,Color("a47948"))
			for j in 3:
				var px=u+22+j*39
				if px<x-pan-14:footprint(px,y+10,.37,1 if (i+j)%2 else -1,PI*.5)
		var floor_y=456
		for i in range(4,9):
			floor_y-=16*smoothstep(i*128-23,i*128,x)
		sailor(x-pan,floor_y-abs(sin(clock*PI/.285))*5,1.22,false,1+int(clock/.1425)%2)
		var rise=smoothstep(.65,6.12,clock)
		for i in 74:
			var u=i*16
			var level=539-166*rise+u*.056+4*sin(clock*4+i*.32)+2*sin(i*.87-clock*3)
			box(u,level,17,660-level,Color("103340"))
			box(u,level,17,4,Color("97dbcc"))
			box(u,level+4,17,9,Color("2d707b"))
			for j in 5:
				box(u,level+13+j*8,17,9,Color(FOG,.1-j*.02))
			for j in 6:
				box(u+sin(clock*2+i+j)*12,level+22+j*37+sin(i*77+j)*12,8+(i*17+j*29)%36,3,Color(FOG,.17))
		for i in 38:
			box(moon+sin(i*13.7+clock*2)*46,602-166*rise+i*6,8+(i*17)%38,3,Color(GLINT,.3))


class Pier:
	extends "res://Scripts/HarborWalk.gd"
	func _ready():pass
	func _process(_delta):pass

	func _draw():
		var t=clock-CUT
		dock(0,576,384)
		for i in 9:
			draw_texture_rect_region(TILES,Rect2(i*64,384,64,64),Rect2(128,0,64,64))
		var walk=clampf((t-2.12)/2.98,0,1)
		var frame=1+int(t*7)%2 if walk<1 else 0
		draw_texture_rect_region(AARON,Rect2(185*walk-70,278,80,110),Rect2(frame*80,0,80,110))
		var level=535+46*(1-smoothstep(0,3.55,t))
		var bob=sin((t-7.1)*3)*1.6
		var p=Vector2(800,level-29+bob)
		# A moving reflection under the hull and a small wake along the gunwale.
		for i in 12:
			box(709+sin(i*7+t*2)*10,level+i*4,182-i*8,3,Color(Color("081626"),.55-i*.038))
		draw_texture_rect(SHIP,Rect2(p-SHIP.get_size()*.5,SHIP.get_size()),false)
		for i in 8:
			var phase=fposmod(t*1.6+i*.13,1)
			box(715+i*21,level-1+sin(i*7+phase*4)*6,18,3,Color(Color("abede2"),1-phase))
		for i in 37:
			var u=i*32
			var y=level+2*sin((t-7.1)*2+i*.5)
			box(u,y,33,4,Color("9cded2"))
			for j in 3:box(u+cos(t+i)*10,y+16+j*29+8*sin(i+j),18+i%16,2,Color("51c9c861"))

class Matte:
	extends "res://Scripts/HarborSky.gd"
	func _draw():
		var bars=1-smoothstep(12.18,END,clock)
		for i in 32:
			box(0,i*4,1152,4,Color(NIGHT,.31*(1-i/32.0)*bars))
			box(0,647-i*6,1152,6,Color(NIGHT,.90*(1-i/32.0)*bars))
		box(0,0,1152,38*bars,NIGHT)
		box(0,648-38*bars,1152,38*bars,NIGHT)
		var fade=1-smoothstep(0,.7,clock)
		box(0,0,1152,648,Color(NIGHT,maxf(fade,1-smoothstep(0,.53,absf(clock-CUT)))))

var stage=Control.new()
var flight=Flight.new()
var ocean=preload("res://Scripts/Dawn.gd").new()
var pier=Pier.new()
var matte=Matte.new()
var caption=Label.new()
var elapsed:=0.0
var done:=false

func _ready():
	add_child(stage)
	move_child(stage,0)
	stage.size=VIEW
	stage.clip_contents=true
	stage.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	for layer in [flight,ocean,pier,matte]:
		stage.add_child(layer)
		layer.size=VIEW
		layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
		layer.set_process(false)
		layer.set_physics_process(false)
	stage.add_child(caption)
	caption.position=Vector2(0,524)
	caption.size=Vector2(1152,74)
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	caption.add_theme_color_override("font_color",matte.PAPER)
	caption.add_theme_font_size_override("font_size",29)
	caption.add_theme_constant_override("outline_size",5)
	caption.add_theme_color_override("font_outline_color",matte.NIGHT)
	fit()
	resized.connect(fit)
	$Skip.text=tr("Atla   ›")
	$Skip.pressed.connect(advance)
	var surf=AudioStreamPlayer.new()
	surf.stream=AudioManager.harbor.stream
	surf.volume_db=-17
	add_child(surf)
	surf.play()

func fit():
	var ratio=minf(size.x/VIEW.x,size.y/VIEW.y)
	stage.scale=Vector2.ONE*ratio
	stage.position=(size-VIEW*ratio)*.5

func _process(delta):
	var before=elapsed
	elapsed+=delta
	for i in 21:
		var t=.14+i*.285
		if before<t and elapsed>=t:flight.sound(flight.STEP,-16,1.04+.08*(i%2))
	for t in [1.36,3.12,4.75,6.04,7.89]:
		if before<t and elapsed>=t:flight.sound(flight.WAVE,-14,.65+.16*sin(t))
	if before<9.55 and elapsed>=9.55:flight.sound(flight.BELL,-14,.82)
	for i in 8:
		var t=8.42+i*.36
		if before<t and elapsed>=t:flight.sound(flight.STEP,-16,.94)
	for layer in [flight,ocean,pier,matte]:
		layer.clock=elapsed
		layer.queue_redraw()
	flight.visible=elapsed<CUT
	ocean.visible=not flight.visible
	pier.visible=ocean.visible
	# Ease from the canoe to the exact playable dock framing.
	var near=1-smoothstep(6.84,11.57,elapsed)
	var focus=Vector2(768,523)
	pier.scale=Vector2.ONE*(1+1.28*near)
	pier.position=near*(VIEW*.5-focus*2.28)
	ocean.scale=Vector2.ONE*(1+.33*near)
	ocean.position=Vector2(-263,-111)*near
	ocean.clock=elapsed-END
	caption.hide()
	for cue in CUES:
		if elapsed>=cue[0] and elapsed<cue[1]:
			caption.text=cue[3 if GameManager.language=="en" else 2]
			caption.modulate.a=smoothstep(0,.24,minf(elapsed-cue[0],cue[1]-elapsed))
			caption.show()
	$Skip.visible=elapsed<12.18
	if elapsed>=END:advance()

func _unhandled_input(event):
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		advance()

func advance():
	if done:return
	done=true
	if GameManager.pending_level.is_empty():
		get_tree().change_scene_to_file.call_deferred("res://Scenes/Levels/Level_04.tscn")
	else:
		GameManager.finish_transition.call_deferred()
