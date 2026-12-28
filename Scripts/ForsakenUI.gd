extends Control

var counter: Label
var menu: Control
var shade: ColorRect
var pause_button: Button
var stage_lit := false
var stage_name := ""

func _ready():
	if has_node("CoinCounter"):
		process_mode = Node.PROCESS_MODE_ALWAYS
		counter = $CoinCounter
		var section = get_node("SectionLabel")
		var stage := int(get_tree().current_scene.get("level_number"))
		section.text = "%d / 4   ·   %s" % [stage,tr(GameManager.ROUTE[stage-1])]
		stage_name=section.text
		section.offset_left=-210
		section.offset_right=210
		menu = $PauseMenu
		shade = $PauseShade
		pause_button = $PauseButton
		if OS.has_feature("web"):pause_button.text="II"
		pause_button.pressed.connect(toggle_pause)
		menu.get_child(0).get_child(1).pressed.connect(toggle_pause)
		menu.get_child(0).get_child(2).pressed.connect(restart_level)
		var box := menu.get_child(0)
		var home := box.get_child(1).duplicate(0) as Button
		home.text = "Ana Menü"
		home.pressed.connect(GameManager.return_to_menu)
		box.add_child(home)
		box.move_child(home,3)
		menu.offset_top -= 34
		menu.offset_bottom += 34
		menu.hide()
		shade.hide()
		return
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var level = get_tree().current_scene
	if level.style_stage < 5:
		set_process(false)
		return
	for child in get_children(): child.hide()
	var ivory := Color("f4e9cb")
	var coin := TextureRect.new()
	coin.name = "CoinIcon"
	coin.texture = load("res://Assets/Forsaken/coin.png")
	coin.position = Vector2(24,22)
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.size = Vector2(42,42)
	coin.custom_minimum_size = Vector2.ZERO
	coin.call_deferred("set_size",Vector2(42,42))
	coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(coin)
	counter = Label.new()
	counter.name = "CoinCounter"
	counter.position = Vector2(90,25)
	counter.add_theme_color_override("font_color",ivory)
	counter.add_theme_font_size_override("font_size",28)
	add_child(counter)
	var section := Label.new()
	section.name = "SectionLabel"
	section.text = "BÖLÜM %d / 4" % level.level_number
	section.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	section.anchor_left = 0.5
	section.anchor_right = 0.5
	section.offset_left = -150
	section.offset_right = 150
	section.offset_top = 28
	section.add_theme_color_override("font_color",ivory)
	section.add_theme_font_size_override("font_size",24)
	add_child(section)
	pause_button = Button.new()
	pause_button.name = "PauseButton"
	pause_button.text = "Ⅱ"
	pause_button.flat = true
	pause_button.anchor_left = 1
	pause_button.anchor_right = 1
	pause_button.offset_left = -76
	pause_button.offset_right = -20
	pause_button.offset_top = 18
	pause_button.offset_bottom = 70
	pause_button.add_theme_font_size_override("font_size",32)
	pause_button.add_theme_color_override("font_color",ivory)
	pause_button.pressed.connect(toggle_pause)
	add_child(pause_button)
	shade = ColorRect.new()
	shade.name = "PauseShade"
	shade.color = Color(0.02,0.06,0.09,0.68)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.hide()
	add_child(shade)
	menu = PanelContainer.new()
	menu.name = "PauseMenu"
	menu.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	menu.offset_left = -250
	menu.offset_right = 250
	menu.offset_top = -155
	menu.offset_bottom = 155
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color("122733")
	frame.border_color = Color("65999b")
	frame.set_border_width_all(2)
	frame.set_corner_radius_all(8)
	frame.content_margin_left = 28
	frame.content_margin_right = 28
	frame.content_margin_top = 22
	frame.content_margin_bottom = 22
	menu.add_theme_stylebox_override("panel",frame)
	add_child(menu)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation",16)
	menu.add_child(box)
	var title := Label.new()
	title.text = "DURAKLATILDI"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size",30)
	title.add_theme_color_override("font_color",ivory)
	box.add_child(title)
	for text in ["Devam et","Bölümü yeniden başlat"]:
		var button := Button.new()
		button.text = text
		button.custom_minimum_size.y = 52
		button.add_theme_font_size_override("font_size",23)
		button.add_theme_color_override("font_color",ivory)
		var normal := StyleBoxFlat.new()
		normal.bg_color = Color("20434b") if text == "Devam et" else Color("122733")
		normal.border_color = Color("65999b")
		normal.set_border_width_all(2)
		normal.set_corner_radius_all(5)
		button.add_theme_stylebox_override("normal",normal)
		var hover := normal.duplicate()
		hover.bg_color = Color("32646a")
		button.add_theme_stylebox_override("hover",hover)
		button.add_theme_stylebox_override("focus",hover)
		button.add_theme_stylebox_override("pressed",hover)
		box.add_child(button)
		if text == "Devam et": button.pressed.connect(toggle_pause)
		else: button.pressed.connect(restart_level)
	var hint := Label.new()
	hint.text = "ESC · Devam et"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size",16)
	hint.add_theme_color_override("font_color",ivory)
	box.add_child(hint)
	menu.hide()

func _process(_delta):
	if counter:
		counter.text = "× %d" % GameManager.score
		if not stage_lit and GameManager.score>GameManager.level_start_score and has_node("SectionLabel"):
			stage_lit=true
			$SectionLabel.modulate=Color("ffce79")
			$SectionLabel.text="Fener yandı"
			var reveal=create_tween()
			reveal.tween_interval(1.4)
			reveal.tween_callback(func(): $SectionLabel.text=stage_name)

func _unhandled_input(event):
	if menu and event.is_action_pressed("ui_cancel"):
		toggle_pause()
		get_viewport().set_input_as_handled()

func toggle_pause():
	var paused := not get_tree().paused
	get_tree().paused = paused
	menu.visible = paused
	shade.visible = paused
	if paused:
		menu.get_child(0).get_child(1).grab_focus()
	else: pause_button.release_focus()

func restart_level():
	GameManager.score = GameManager.level_start_score
	get_tree().paused = false
	get_tree().reload_current_scene()
