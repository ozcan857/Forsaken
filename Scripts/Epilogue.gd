extends Control

var done:=false
var story=preload("res://Scripts/Homecoming.gd").new()
var preview:=false

func _ready():
	# Running this scene alone (F6) previews the ending without fabricating a score.
	preview=GameManager.current_level!=GameManager.ROUTE.size()
	story.beacons=GameManager.beacons
	story.english=GameManager.language=="en"
	add_child(story)
	move_child(story,0)
	fit()
	resized.connect(fit)
	story.ended.connect(advance)
	story.coda_started.connect($Skip.hide)
	$Skip.text=tr("Atla   ›")
	$Skip.pressed.connect(skip_to_coda)

func fit():
	var ratio=minf(size.x/1152.0,size.y/648.0)
	story.scale=Vector2.ONE*ratio
	story.position=(size-Vector2(1152,648)*ratio)*.5

func _unhandled_input(event):
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		skip_to_coda()

func skip_to_coda():
	if story.clock < story.LENGTH:
		story.clock=story.LENGTH-0.001

func advance():
	if done:return
	done=true
	if preview:GameManager.return_to_menu.call_deferred()
	else:GameManager.finish_transition.call_deferred()
