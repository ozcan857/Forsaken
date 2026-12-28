extends "res://Scripts/player.gd"

var canoe
var air_speed:=0.0
var lift:=0.0

func _physics_process(delta):
	if not movement_enabled:
		if canoe:
			canoe.reset_boat()
			canoe=null
		super(delta)
		return
	if not canoe:
		super(delta)
		if is_on_floor():
			for i in get_slide_collision_count():
				var body=get_slide_collision(i).get_collider()
				if body and body.has_method("row") and not body.at_shore():
					canoe=body
					canoe.rowing=true
					air_speed=0
					lift=0
					velocity=Vector2.ZERO
					break
		return
	var axis=Input.get_axis("ui_left","ui_right")
	canoe.row(axis,delta)
	if axis!=0:player_sprite.flip_h=axis<0
	if Input.is_action_just_pressed("Jump") and lift<=0:
		if canoe.at_shore():
			canoe.rowing=false
			canoe=null
			jump()
			velocity.x=axis*move_speed
			move_and_slide()
			return
		air_speed=650
		get_node("/root/AudioManager").jump_sfx.play()
	lift=maxf(0,lift+air_speed*delta)
	air_speed=air_speed-1800*delta if lift>0 else 0.0
	canoe.grounded=lift<=0
	position.x=move_toward(position.x,canoe.position.x,delta*610)
	position.y=canoe.position.y+26-lift

func player_animations():
	if canoe:
		particle_trails.emitting=false
		player_sprite.play("Jump" if lift>0 else "Idle")
	else:super()
