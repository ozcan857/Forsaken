extends Control

const VIEW=Vector2(1152,648)
const CUT=9.8
const END=12.6
const STONE=preload("res://Scripts/TempleStone.gd")
const CUES=[
	[.56,3.55,"Aynı ahtapot kayaya da kazınmıştı.","The same octopus was carved into the rock."],
	[4.56,6.85,"Deniz çekildi. İzler yine karşımdaydı.","As the tide went out, the footprints returned."],
	[7.05,9.35,"Beni tapınağa götürdüler.","They led me into the temple."]
]

class Vista:
	extends "res://Scripts/StraitSky.gd"

	func _draw():
		sky(263,136,311)
		sea(311,263)
		for i in 8:
			cliff(i*181-110-clock*3,327,245,109+(i*73)%111,Color("183848"))
		haze(271,1.3)
		cliff(-172,444,394,397,DEEP)
		cliff(847,449,472,389,DEEP)
		cliff(953,467,361,458,NIGHT)

# Reuse the marks and sounds from the ending, with this scene's own timeline.
class Causeway:
	extends "res://Scripts/Homecoming.gd"

	func _ready(): pass
	func _process(_delta): pass

	func arch():
		var p=Vector2(576,328)
		poly([Vector2(279,469),Vector2(328,218),Vector2(455,154),Vector2(511,75),Vector2(592,55),Vector2(663,85),Vector2(703,158),Vector2(821,200),Vector2(882,470)],Color("102a39"))
		for side in [-1,1]:
			for i in 3:
				var x=576+side*(137+i*67)
				pillar(x-25,464,50,238-i*35,Color("28505c").darkened(i*.16))
				box(x-5,268+i*37,10,39,Color("4c8e90"))
		draw_circle(p,134,ROCK)
		draw_circle(p,110,NIGHT)
		box(466,328,220,142,NIGHT)
		for i in 17:
			var a=PI+i*PI/17
			draw_arc(p,123,a,a+.166,8,Color("467477"),18)
			draw_arc(p,110,a,a+.17,8,Color("69bfb1"),3)
		for side in [-1,1]:
			box(575+side*110,328,3,121,Color("69bfb1"))
		var crest=Vector2(576,150)
		var glow=.48+.52*smoothstep(1.6,3.4,clock)
		halo(crest,129*glow,Color("62ffe2"))
		draw_circle(crest,77,DEEP)
		for i in 18:
			var a=TAU*i/18
			draw_arc(crest,72,a,a+.26,7,Color("83e7cc"),4)
		draw_texture_rect(COIN,Rect2(513,87,126,126),false,Color(.5,1.57,2.7)*Color(glow,glow,glow,1))
		for i in 5:
			var w=57+12*i
			box(576-w,382+12*i,2*w,12,Color("152e3f"))
			box(576-w,382+12*i,2*w,3,Color("52777b"))
		for i in 8:
			var w=109+i*31
			var y=442+i*15+i*i*2
			var h=17+i*4
			poly([Vector2(576-w,y),Vector2(576+w,y),Vector2(607+w,y+h),Vector2(545-w,y+h)],Color("4e7478").darkened(.055*(i%3)))
			box(576-w,y,2*w,3,Color("90b5a5"))
			box(576+(i%2*2-1)*w*.38,y,3,h,DEEP)
		for i in 10:
			var side=1 if i%2 else -1
			var k=.25+.104*i
			footprint(576+side*27*k,394+10*i+i*i*2,k,side,side*.16)

	func ebb():
		var drop=smoothstep(2.17,7.08,clock)
		var level=240+385*drop+sin(clock*2)*4
		for i in 73:
			var x=i*16
			var y=level+4*sin(i*.34+clock*2)+2*sin(i*.87-clock*3)
			box(x,y,17,660-y,Color("103441"))
			box(x,y,17,4,Color("8ad8cb"))
			box(x,y+4,17,8,Color("337783"))
			for j in 6:
				box(x,y+12+j*9,17,10,Color(FOG,.11-j*.018))
		for i in 220:
			var y=level+fmod(i*97+clock*26,420)
			var x=fposmod(i*483+sin(clock*2+i)*18,1190)-30
			if y<649:box(x,y,15+i%33,3,Color(FOG,.09+.06*sin(clock+i)))
		for i in 52:
			var y=level+7+6*i
			box(263+sin(clock*2+i*38.71)*(25+i),y,7+(i*17)%38,3,Color(GLINT,.32))
			box(568+sin(clock*2+i*27)*(36+i),y,12+i%31,3,Color("71ebce",.23))
		for i in 35:
			var t=fposmod(clock*.89+i*.17,1)
			var x=576+(-1 if i%2 else 1)*(110+(i*37)%119)
			var y=252+213*t*t
			if y<level:box(x,y,2,3+9*t,Color(FOG,.57))
		haze(level+21,1.0)

	func _draw():
		arch()
		ebb()
		for i in 152:
			var p=Vector2(fposmod(i*473-clock*86,1180),fposmod(i*157+clock*290,650))
			line(p,p+Vector2(-4,14),Color(PAPER,.14),1)

class Interior:
	extends "res://Scripts/Sanctum.gd"
	func _ready(): pass
	func _process(_delta): pass
	func _draw():
		STONE.blocks(self,-128,448,704)
		box(320,448,184,7,SUN)
		seal(411,448,false)
		var f=clampf((clock-CUT)/1.68,0,1)
		var frame=1+int(f*10)%2 if f<1 else 0
		draw_texture_rect_region(AARON,Rect2(115*f,343,80,110),Rect2(frame*80,0,80,110))
		for i in 37:
			var y=535+2*sin(clock*2+i*.5)
			box(i*32,y,33,4,Color("87dbc5"))
			for j in 3:box(i*32+cos(clock+i)*10,y+16+j*29+8*sin(i+j),18+i%16,2,Color("51c9c861"))

class Matte:
	extends "res://Scripts/HarborSky.gd"
	func _draw():
		var bars=1-smoothstep(11.5,END,clock)
		for i in 32:
			box(0,i*4,1152,4,Color(NIGHT,.31*(1-i/32.0)*bars))
			box(0,647-i*6,1152,6,Color(NIGHT,.90*(1-i/32.0)*bars))
		box(0,0,1152,38*bars,NIGHT)
		box(0,648-38*bars,1152,38*bars,NIGHT)
		var fade=1-smoothstep(0,.7,clock)
		box(0,0,1152,648,Color(NIGHT,maxf(fade,1-smoothstep(0,.53,absf(clock-CUT)))))

var stage=Control.new()
var vista=Vista.new()
var path_art=Causeway.new()
var vault=preload("res://Scripts/TempleVault.gd").new()
var interior=Interior.new()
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
	for layer in [vista,path_art,vault,interior,matte]:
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
	if before<2.22 and elapsed>=2.22:path_art.sound(path_art.BELL,-15,.64)
	for t in [2.67,4.22,5.57,6.83]:
		if before<t and elapsed>=t:path_art.sound(path_art.WAVE,-15-(t-2.67),.55+.04*t)
	for t in [8.02,8.49,8.96,10.15,10.55,10.95,11.35]:
		if before<t and elapsed>=t:path_art.sound(path_art.STEP,-15,.93)
	for layer in [vista,path_art,vault,interior,matte]:
		layer.clock=elapsed
		layer.queue_redraw()
	vista.visible=elapsed<CUT
	path_art.visible=vista.visible
	vault.visible=not vista.visible
	interior.visible=vault.visible
	var zoom=1.29-.29*smoothstep(.35,4.85,elapsed)+2.75*pow(smoothstep(7.19,10.45,elapsed),3)
	path_art.scale=Vector2.ONE*zoom
	path_art.position=Vector2(576,328)*(1-zoom)+Vector2.DOWN*(67*(1-smoothstep(.35,4.85,elapsed))-36*smoothstep(4.5,7.3,elapsed))
	caption.hide()
	for cue in CUES:
		if elapsed>=cue[0] and elapsed<cue[1]:
			caption.text=cue[3 if GameManager.language=="en" else 2]
			caption.modulate.a=smoothstep(0,.24,minf(elapsed-cue[0],cue[1]-elapsed))
			caption.show()
	$Skip.visible=elapsed<11.5
	if elapsed>=END:advance()

func _unhandled_input(event):
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		advance()

func advance():
	if done:return
	done=true
	if GameManager.pending_level.is_empty():
		get_tree().change_scene_to_file.call_deferred("res://Scenes/Levels/Level_03.tscn")
	else:
		GameManager.finish_transition.call_deferred()
