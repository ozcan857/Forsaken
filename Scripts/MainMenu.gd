extends Control

const PLANK=preload("res://Scripts/Driftwood.gd")
const GOLD=Color("ffce79")
const PAPER=Color("fff0c9")
@onready var quay=$Quay
@onready var actions=$Quay/Actions
var sheet:Control
var last:Button
var busy=false
var movie:VideoStreamPlayer
var skip:Button
var prompt:Label
var playing=false
var subtitles:Label
var stalled := 0.0
var last_time := -1.0

func _ready():
	resized.connect(layout)
	layout()
	actions.get_node("Exit").visible=not OS.has_feature("web")
	var callbacks=[begin,controls,settings,close_game]
	for i in actions.get_child_count():
		bind(actions.get_child(i),callbacks[i])
	prompt=caption("↑ ↓   Seç      Enter   Onayla",559,17,GOLD,quay)
	actions.get_child(0).grab_focus()
	AudioManager.harbor.volume_db=-14
	AudioManager.harbor.play()
	actions.modulate.a=0
	create_tween().tween_property(actions,"modulate:a",1.0,.32)

func layout():
	var ratio=minf(size.x/1152,size.y/648)
	quay.scale=Vector2.ONE*ratio
	quay.position=(size-Vector2(1152,648)*ratio)*.5

func bind(b:Button,callback:Callable):
	b.pressed.connect(func():
		if busy:return
		AudioManager.fx("back" if b.text=="Geri" else "confirm")
		callback.call())
	b.focus_entered.connect(func():
		if is_node_ready():AudioManager.fx("focus"))

func caption(value,y,pixels,c,parent):
	var l=Label.new()
	l.text=value
	l.position=Vector2(35,y)
	l.size.x=540
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color",c)
	l.add_theme_font_size_override("font_size",pixels)
	l.add_theme_color_override("font_shadow_color",Color("071725"))
	l.add_theme_constant_override("shadow_offset_y",2)
	l.mouse_filter=MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func choice(value,y,callback):
	var b=PLANK.new()
	b.size=Vector2(358,56)
	b.position=Vector2(125,y)
	b.text=value
	sheet.add_child(b)
	bind(b,callback)
	return b

func panel(title):
	last=get_viewport().gui_get_focus_owner()
	actions.hide()
	prompt.hide()
	sheet=Control.new()
	quay.add_child(sheet)
	if title: caption(title,216,25,GOLD,sheet)

func controls():
	panel("Kontroller")
	var rows=[["←   →","Yürü"],["Boşluk","Zıpla"],["J   /   X","Yakın saldırı"],["Esc","Duraklat"],
		["←   →","Kürek çek"],["Boşluk","Engelin üzerinden atla"],["Sağ + Boşluk","Kıyıya atla"]]
	for i in rows.size():
		for j in 2:
			var y=252+i*27 if i<4 else 391+(i-4)*27
			var l=caption(rows[i][j],y,18,GOLD if j==0 else PAPER,sheet)
			l.size.x=156 if j==0 else 255
			l.position.x=101 if j==0 else 277
			l.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT if j==0 else HORIZONTAL_ALIGNMENT_LEFT
	caption("Kanoda",359,20,GOLD,sheet)
	caption("Ahtapotun üstüne düşersen onu ezip sıçrarsın.",475,16,PAPER,sheet)
	caption("Her bölümde bir sikke alırsan dört fener de yanar.",497,16,GOLD,sheet)
	choice("Geri",536,back).grab_focus()

func settings():
	panel("")
	var label=caption("Ses",207,22,PAPER,sheet)
	label.position.x=125
	label.size.x=160
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
	var readout=caption(volume_text(),207,22,GOLD,sheet)
	readout.position.x=325
	readout.size.x=160
	readout.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	var volume=preload("res://Scripts/TideSlider.gd").new()
	volume.name="Volume"
	volume.position=Vector2(91,237)
	volume.size=Vector2(428,70)
	sheet.add_child(volume)
	volume.value_changed.connect(func(level):
		GameManager.set_volume(roundi(level))
		readout.text=volume_text())
	caption("←  →   veya ahtapotu sürükle",308,16,PAPER,sheet)
	var language=caption("Dil",363,21,PAPER,sheet)
	language.position.x=125
	language.size.x=104
	language.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
	var group=ButtonGroup.new()
	for code in ["tr","en"]:
		var b=Button.new()
		b.name=code
		b.text="Türkçe" if code=="tr" else "English"
		b.toggle_mode=true
		b.button_group=group
		b.button_pressed=GameManager.language==code
		b.position=Vector2(230 if code=="tr" else 361,355)
		b.size=Vector2(123,46)
		b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
		b.add_theme_font_size_override("font_size",18)
		for state in ["normal","pressed","hover","hover_pressed","focus"]:
			var style=StyleBoxFlat.new()
			var active=state in ["pressed","hover_pressed"]
			style.bg_color=GOLD if active else Color("0c2231")
			style.border_color=GOLD if active or state=="hover" else Color("957758")
			style.set_border_width_all(1)
			if state=="focus":
				style.draw_center=false
				style.border_color=PAPER
				style.set_expand_margin_all(3)
				style.set_border_width_all(2)
			b.add_theme_stylebox_override(state,style)
			b.add_theme_color_override("font_"+state+"_color",Color("0d2330") if active else PAPER)
		b.add_theme_color_override("font_color",PAPER)
		sheet.add_child(b)
		bind(b,func():
			GameManager.set_language(code)
			readout.text=volume_text()
			for item in actions.get_children()+sheet.get_children(): item.queue_redraw())
	if not OS.has_feature("web"):
		var screen=choice(screen_text(),435,toggle_screen)
		screen.name="Screen"
	choice("Geri",510,back)
	volume.grab_focus()

func volume_text():
	if GameManager.volume==0:return "Kapalı"
	return ("%%%d" if GameManager.language=="tr" else "%d%%") % GameManager.volume

func screen_text():
	return "Pencereye dön" if get_window().mode==Window.MODE_FULLSCREEN else "Tam ekran"

func toggle_screen():
	get_window().mode=Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
	sheet.get_node("Screen").text=screen_text()
	sheet.get_node("Screen").queue_redraw()

func back():
	if not sheet:return
	sheet.queue_free()
	sheet=null
	actions.show()
	prompt.show()
	if last:last.grab_focus()
	else:actions.get_child(0).grab_focus()

func _unhandled_input(event):
	if playing and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept")):
		start_level()
	elif sheet and event.is_action_pressed("ui_cancel"):
		AudioManager.fx("back")
		back()

func begin():
	busy=true
	actions.hide()
	prompt.hide()
	GameManager.new_voyage()
	movie=VideoStreamPlayer.new()
	movie.size=Vector2(1152,648)
	movie.expand=true
	movie.stream=preload("res://Assets/Forsaken/Prologue.ogv")
	quay.add_child(movie)
	AudioManager.harbor.stop()
	subtitles=caption("",0,29,PAPER,movie)
	subtitles.position=Vector2(0,527)
	subtitles.size=Vector2(1152,72)
	subtitles.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	subtitles.add_theme_constant_override("outline_size",5)
	subtitles.add_theme_color_override("font_outline_color",Color("051620"))
	skip=Button.new()
	skip.text="Atla   ›"
	skip.position=Vector2(1000,22)
	skip.size=Vector2(125,42)
	skip.add_theme_font_size_override("font_size",18)
	quay.add_child(skip)
	skip.pressed.connect(start_level)
	movie.finished.connect(start_level)
	playing=true
	movie.play()


func start_level():
	if not playing:return
	playing=false
	movie.stop()
	var curtain=CanvasLayer.new()
	curtain.layer=110
	get_tree().root.add_child(curtain)
	var dark=ColorRect.new()
	dark.color=Color("061624")
	curtain.add_child(dark)
	dark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var reveal=curtain.create_tween()
	reveal.tween_interval(.08)
	reveal.tween_property(dark,"modulate:a",0.0,.55)
	reveal.tween_callback(curtain.queue_free)
	AudioManager.harbor.stop()
	get_tree().change_scene_to_file.call_deferred("res://Scenes/Levels/Level_01.tscn")

func close_game():
	busy=true
	for sound in AudioManager.effects.values(): sound.stop()
	await get_tree().create_timer(.15).timeout
	get_tree().quit()

func _exit_tree():
	AudioManager.harbor.stop()

# Start and end in seconds, Turkish, English. Video contains no baked subtitles.
const INTRO_LINES = [[0.65, 4.6, "Kırk üç gün sonra evime döndüm.", "After forty-three days, I came home."],
	[5.35, 8.75, "Liman bıraktığım gibiydi.", "The harbor was just as I’d left it."],
	[10.57, 12.85, "İnsanlar yoktu.", "The people were gone."],
	[13.75, 17.26, "Bütün izler denize gidiyordu.", "Every trail led into the sea."],
	[17.95, 20.65, "Hiçbiri geri dönmüyordu.", "Not one led back."],
	[21.05, 23.4, "İzlerini takip ettim.", "I followed them."]]

func _process(delta):
	if not playing:return
	var t=movie.stream_position
	stalled=stalled+delta if is_equal_approx(t,last_time) else 0.0
	last_time=t
	if stalled>4.0:
		start_level()
		return
	subtitles.visible=false
	for cue in INTRO_LINES:
		if t>=cue[0] and t<cue[1]:
			subtitles.text=cue[3 if GameManager.language=="en" else 2]
			subtitles.modulate.a=clampf(minf(t-cue[0],cue[1]-t)/.21,0.0,1.0)
			subtitles.visible=true
			break
