extends "res://Scripts/MainMenu.gd"

func _ready():
	resized.connect(layout)
	layout()
	quay.beacons=GameManager.beacons
	caption("Sisli kıyı",215,30,GOLD,quay)
	var lights=0
	for i in 4:
		if GameManager.beacons & (1 << i):lights+=1
	caption(tr("%d / 4 fener")%lights,293,21,PAPER,quay)
	caption(tr("%d / 104 sikke")%GameManager.score,355,21,GOLD,quay)
	sheet=Control.new()
	quay.add_child(sheet)
	choice("Yeniden oyna",454,replay).grab_focus()
	choice("Ana menü",524,GameManager.return_to_menu)
	AudioManager.harbor.play()

func replay():
	GameManager.new_voyage()
	get_tree().change_scene_to_file("res://Scenes/Levels/Level_01.tscn")

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):GameManager.return_to_menu()
