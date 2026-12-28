extends Control

const LOGBOOK = [
	"Boğazdan bir çan sesi geldi.\nKaybolan gemilerden biri hâlâ orada.",
	"Kayalara kazınmış bir ahtapot…\nTapınağın yolunu buldum.",
	"Tapınağın son kapısı denizin öbür ucunda.\nİskelede bir kano bekliyor.",
	"Son kapıyı geçtim.\nSisin içinden bir gemi çanı cevap verdi."
]
var video: VideoStreamPlayer
var done := false

func _ready():
	video = VideoStreamPlayer.new()
	video.name = "TransitionVideo"
	video.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	video.expand = true
	video.stream = preload("res://Assets/Forsaken/chase_transition.ogv")
	add_child(video)
	video.finished.connect(advance)
	var entry=Label.new()
	entry.position=Vector2(0,82)
	entry.size=Vector2(size.x,100)
	entry.text=tr(LOGBOOK[GameManager.current_level-1])
	entry.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	entry.add_theme_font_size_override("font_size",28)
	entry.add_theme_color_override("font_color",Color("fff0c9"))
	entry.add_theme_constant_override("shadow_offset_y",2)
	entry.add_theme_color_override("font_shadow_color",Color("081726"))
	add_child(entry)
	resized.connect(func(): entry.size.x=size.x)
	var skip=Button.new()
	skip.text=tr("Atla   ›")
	skip.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	skip.offset_left=-148
	skip.offset_right=-24
	skip.offset_top=22
	skip.offset_bottom=64
	skip.pressed.connect(advance)
	add_child(skip)
	video.play()
	await get_tree().create_timer(6.0).timeout
	advance()

func _unhandled_input(event):
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
		advance()

func advance():
	if done:return
	done=true
	GameManager.finish_transition.call_deferred()
