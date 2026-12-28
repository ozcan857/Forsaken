extends Area2D

# Define the next scene to load in the inspector
@export var next_scene : PackedScene
var entering := false

# Load next level scene when player collide with level finish door.
func _on_body_entered(body):
	if body.is_in_group("Player"):
		if entering: return
		entering = true
		var level = get_tree().current_scene
		if level.get("style_stage") != null and level.style_stage >= 6:
			body.movement_enabled = false
			AudioManager.level_complete_sfx.play()
			GameManager.transition_to.call_deferred(next_scene)
			return
		get_tree().call_group("Player", "death_tween") # death_tween is called here just to give the feeling of player entering the door.
		AudioManager.level_complete_sfx.play()
		SceneTransition.load_scene(next_scene)
