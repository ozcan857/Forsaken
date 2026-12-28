extends Control

const VIEW = Vector2(1152,648)
const REVEAL = 3.6
const SHORE = 9.0
const END = 11.6
const BELL = preload("res://Assets/Forsaken/SFX/pier_bell.wav")
const STEP = preload("res://Assets/Forsaken/SFX/footstep.wav")
const WAVE = preload("res://Assets/Forsaken/SFX/splash.wav")
const CUES = [
	[.82,3.37,"Boğazdan bir çan sesi geldi.","A bell rang out across the strait."],
	[4.18,6.35,"O yırtık yelkeni tanıdım.","I knew that torn sail."],
	[6.52,8.88,"Kayıp gemilerden biriydi.","It was one of the missing ships."]
]

class Coast:
	extends "res://Scripts/StraitSky.gd"

	func _draw():
		if clock < REVEAL:
			draw_harbor(3456+clock*39)
		elif clock < SHORE:
			var t=clock-REVEAL
			var moon=865-t*9
			sky(moon,149,329)
			sea(329,moon)
			box(0,0,1152,648,Color("12304842"))
			for i in 8:
				cliff(i*208-144-t*12,337,248,102+(i*79)%128,Color("1b3949"))
			haze(292,1.8)
			cliff(-130-t*21,386,417,340,DEEP)
			cliff(995-t*21,387,328,289,DEEP)
		else:
			super._draw()

# Draw only the ship, without starting the level's gameplay or checkpoint logic.
class Vessel:
	extends "res://Scripts/Wreck.gd"

	func _ready(): pass
	func _process(_delta): pass

	func pose(t):
		var u=(t-REVEAL)/(SHORE-REVEAL)
		var k=lerpf(.64,1.03,u)
		var pivot=Vector2(684-191*u,438+83*u+4*sin(t*2))
		scale=Vector2.ONE*k
		rotation=.012*sin(t*1.6)
		position=pivot-Vector2(2368,543).rotated(rotation)*k
		warning_time=1.0 if t>6.28 and t<8.36 else 0.0
		modulate=Color("244156").lerp(Color.WHITE,smoothstep(3.94,6.53,t))

	func _draw():
		shipwreck()
		for i in 12:
			draw_texture_rect_region(TILES,Rect2(1984+64*i,384,64,64),Rect2(128,0,64,64))

class Foreground:
	extends "res://Scripts/StraitSky.gd"

	func shore(x,y,k,walk):
		for j in 8:
			var left=x+(j-8)*64
			for row in 5:
				draw_texture_rect_region(TILES,Rect2(left,y+row*64,64,64),Rect2(0 if row==0 else 64,0,64,64))
		lantern(x-459,y)
		var frame=1+int(clock*6)%2 if walk else 0
		var actor=x-357 if clock>=SHORE else x-69-123*maxf(0,1-clock/1.2)
		draw_texture_rect_region(AARON,Rect2(actor-40*k,y-104*k,80*k,110*k),Rect2(frame*80,0,80,110))

	func mist():
		var u=(clock-REVEAL)/(SHORE-REVEAL)
		var veil=1-smoothstep(3.86,6.24,clock)
		for i in 8:
			haze(147+i*45,veil*1.45)
		var y=438+83*u+4*sin(clock*2)
		var x=684-191*u
		# Break the outline at the waterline as the hull rolls.
		for i in 48:
			var edge=x+(i-24)*(7+4.3*u)
			var crest=y-11+sin(i*.46+clock*2)*3+sin(clock*1.6)*(edge-x)*.012
			box(edge,crest,12,17,Color("102933"))
			box(edge,crest,12,2,Color(FOG,.17+.13*sin(i+clock)))
		for i in 45:
			var a=x+(i-22)*(8+5*u)+sin(i+clock*3)*14
			box(a,y-3+(i*13)%25,12+i%26,3,Color(FOG,.16))
		for j in [-1,1]:
			for i in 16:
				box(x+j*(115+71*u)+sin(clock*3+i*34)*15,y+i*4,5+i%13,3,Color(SUN,.23))
		haze(y-51,1.15)
		cliff(-59-u*170,610,282,258,NIGHT)
		cliff(1030-u*107,631,404,192,NIGHT)
		for i in 115:
			var p=Vector2(fposmod(i*473-clock*86,1180),fposmod(i*157+clock*290,580))
			line(p,p+Vector2(-4,14),Color(PAPER,.15*u),1)

	func _draw():
		if clock<REVEAL:
			shore(546-clock*20,446,1.42,clock<1.2)
			haze(396,1+clock*.42)
		elif clock<SHORE:
			mist()
		else:
			shore(512,448,1.0,false)
		var bars=1-smoothstep(10.47,END,clock)
		for i in 32:
			box(0,i*4,1152,4,Color(NIGHT,.31*(1-i/32.0)*bars))
			box(0,647-i*6,1152,6,Color(NIGHT,.90*(1-i/32.0)*bars))
		box(0,0,1152,38*bars,NIGHT)
		box(0,648-38*bars,1152,38*bars,NIGHT)
		var fade=1-smoothstep(0,.65,clock)
		for cut in [REVEAL,SHORE]:
			fade=maxf(fade,1-smoothstep(0,.29,absf(clock-cut)))
		box(0,0,1152,648,Color(NIGHT,fade))

var stage=Coast.new()
var vessel=Vessel.new()
var front=Foreground.new()
var caption=Label.new()
var surf=AudioStreamPlayer.new()
var elapsed:=0.0
var done:=false

func _ready():
	add_child(stage)
	move_child(stage,0)
	stage.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	stage.add_child(vessel)
	stage.add_child(front)
	for layer in [stage,vessel,front]:
		layer.size=VIEW
		layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
		layer.set_process(false)
	# Ship coordinates are shared with the level and extend to x=2752.
	vessel.size=Vector2(2800,648)
	vessel.hide()
	stage.add_child(caption)
	caption.position=Vector2(0,524)
	caption.size=Vector2(1152,74)
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	caption.add_theme_color_override("font_color",stage.PAPER)
	caption.add_theme_font_size_override("font_size",29)
	caption.add_theme_constant_override("outline_size",5)
	caption.add_theme_color_override("font_outline_color",stage.NIGHT)
	fit()
	resized.connect(fit)
	$Skip.text=tr("Atla   ›")
	$Skip.pressed.connect(advance)
	surf.stream=AudioManager.harbor.stream
	surf.volume_db=-17
	add_child(surf)
	surf.play()

func fit():
	var ratio=minf(size.x/VIEW.x,size.y/VIEW.y)
	stage.scale=Vector2.ONE*ratio
	stage.position=(size-VIEW*ratio)*.5

func sound(sample,db,pitch):
	var emitter=AudioStreamPlayer.new()
	emitter.stream=sample
	emitter.volume_db=db
	emitter.pitch_scale=pitch
	add_child(emitter)
	emitter.finished.connect(emitter.queue_free)
	emitter.play()

func _process(delta):
	var before=elapsed
	elapsed+=delta
	for t in [.22,.58,.94]:
		if before<t and elapsed>=t:sound(STEP,-16,1.0)
	if before<.97 and elapsed>=.97:sound(BELL,-13,.86)
	if before<3.45 and elapsed>=3.45:sound(WAVE,-17,.76)
	if before<6.54 and elapsed>=6.54:sound(BELL,-8,.86)
	if before<8.91 and elapsed>=8.91:sound(WAVE,-15,.84)
	for layer in [stage,vessel,front]:
		layer.clock=elapsed
		layer.queue_redraw()
	vessel.visible=elapsed>=REVEAL and elapsed<SHORE
	if vessel.visible:vessel.pose(elapsed)
	caption.hide()
	for cue in CUES:
		if elapsed>=cue[0] and elapsed<cue[1]:
			caption.text=cue[3 if GameManager.language=="en" else 2]
			caption.modulate.a=smoothstep(0,.24,minf(elapsed-cue[0],cue[1]-elapsed))
			caption.show()
	$Skip.visible=elapsed<10.47
	if elapsed>=END:advance()

func _unhandled_input(event):
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		advance()

func advance():
	if done:return
	done=true
	if GameManager.pending_level.is_empty():
		get_tree().change_scene_to_file.call_deferred("res://Scenes/Levels/Level_02.tscn")
	else:
		GameManager.finish_transition.call_deferred()
