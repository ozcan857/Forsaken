extends Node2D

const ROUTE = ["Sisli Liman","Kayalık Boğaz","Batık Tapınak","Açık Deniz"]
var score := 0
var level_start_score := 0
var current_level := 1
var pending_level := ""
var volume := 100
var language := "tr"
var beacons := 0

const SETTINGS_PATH = "user://forsaken_sound.cfg"
var save_timer := Timer.new()

var english := preload("res://Scripts/English.gd").build()

func _ready():
	if OS.has_feature("web"):
		TranslationServer.add_translation(preload("res://Scripts/English.gd").web_turkish())
	var prefs := ConfigFile.new()
	if prefs.load(SETTINGS_PATH)==OK:
		set_volume(int(prefs.get_value("audio","volume",100)),false)
		language="en" if prefs.get_value("ui","language","tr")=="en" else "tr"
	apply_language()
	save_timer.one_shot=true
	save_timer.process_mode=Node.PROCESS_MODE_ALWAYS
	save_timer.timeout.connect(save_settings)
	add_child(save_timer)

func set_volume(level:int, remember:=true):
	volume=clampi(level,0,100)
	AudioServer.set_bus_mute(0,volume==0)
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.01,volume/100.0)))
	if remember:save_timer.start(.3)

func apply_language():
	# Turkish is the source text. Avoid Godot's English fallback in Turkish mode.
	if language=="en":
		TranslationServer.add_translation(english)
	else:
		TranslationServer.remove_translation(english)
	TranslationServer.set_locale(language)

func set_language(code:String):
	language=code
	apply_language()
	save_settings()

func save_settings():
	var prefs := ConfigFile.new()
	prefs.set_value("ui","language",language)
	prefs.set_value("audio","volume",volume)
	if prefs.save(SETTINGS_PATH)!=OK:
		push_warning("Ayarlar kaydedilemedi.")

func _exit_tree():
	if is_instance_valid(save_timer) and not save_timer.is_stopped():save_settings()

func new_voyage():
	score=0
	level_start_score=0
	current_level=1
	pending_level=""
	beacons=0

func add_score():
	score+=1

func load_next_level(next_scene:PackedScene):
	get_tree().change_scene_to_packed(next_scene)

func transition_to(next_scene: PackedScene):
	# Record one light per completed leg, after any restarts.
	if score>level_start_score:
		beacons |= 1 << (current_level-1)
	pending_level = next_scene.resource_path if next_scene else ""
	get_tree().paused = false
	if pending_level.is_empty():
		get_tree().change_scene_to_file("res://Scenes/Forsaken/Epilogue.tscn")
	elif current_level == 1:
		get_tree().change_scene_to_file("res://Scenes/Forsaken/StraitPassage.tscn")
	elif current_level == 2:
		get_tree().change_scene_to_file("res://Scenes/Forsaken/TemplePassage.tscn")
	elif current_level == 3:
		get_tree().change_scene_to_file("res://Scenes/Forsaken/SeaPassage.tscn")
	else:
		get_tree().change_scene_to_file("res://Scenes/Forsaken/VideoTransition.tscn")

func finish_transition():
	if pending_level.is_empty():
		get_tree().change_scene_to_file("res://Scenes/Forsaken/Finished.tscn")
	else:
		get_tree().change_scene_to_file(pending_level)

func return_to_menu():
	get_tree().paused=false
	get_tree().change_scene_to_file("res://Scenes/Forsaken/MainMenu.tscn")
