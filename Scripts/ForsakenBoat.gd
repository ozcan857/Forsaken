extends AnimatableBody2D

@export var travel_distance : float = 384.0
@export var move_speed : float = 135.0
@export var wait_time : float = 0.0
@export var accel_time : float = 0.0
@export var start_delay : float = 0.0
@export var bob_amplitude : float = 2.0
@export var bob_speed : float = 2.6

var anchor := Vector2.ZERO
var sprite_base_y := 0.0
var bob_clock := 0.0
var state_timer := 0.0
var moving_forward := true
var current_offset := 0.0
var current_velocity := 0.0
var state := "wait_start"

@onready var boat_sprite : Sprite2D = get_node_or_null("BoatSprite")

func _ready():
	anchor = position
	sync_to_physics = true
	collision_layer = 1
	collision_mask = 0
	if not boat_sprite:
		boat_sprite = Sprite2D.new()
		boat_sprite.name = "BoatSprite"
		boat_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		boat_sprite.texture = load("res://Assets/Forsaken/boat.png")
		add_child(boat_sprite)
	sprite_base_y = boat_sprite.position.y
	if not has_node("DeckCollision"):
		var collision := CollisionShape2D.new()
		collision.name = "DeckCollision"
		var rect := RectangleShape2D.new()
		rect.size = Vector2(172, 24)
		collision.shape = rect
		collision.position = Vector2(0, 14)
		collision.one_way_collision = true
		collision.one_way_collision_margin = 16.0
		add_child(collision)
	state = "wait_start"
	state_timer = maxf(0.0, wait_time + start_delay)

func _physics_process(delta: float):
	bob_clock += delta
	if boat_sprite and bob_amplitude > 0.0:
		boat_sprite.position.y = sprite_base_y + sin(bob_clock * bob_speed) * bob_amplitude

	var dist := absf(travel_distance)
	if dist < 1.0 or move_speed <= 0.0:
		return

	var dir := signf(travel_distance)
	if state == "wait_start":
		current_velocity = 0.0
		state_timer -= delta
		if state_timer <= 0.0:
			state = "move_forward"
	elif state == "wait_end":
		current_velocity = 0.0
		state_timer -= delta
		if state_timer <= 0.0:
			state = "move_back"

	if state == "move_forward":
		var remaining := dist - current_offset
		var step := _compute_step(remaining, delta)
		current_offset = minf(dist, current_offset + step)
		if current_offset >= dist - 0.01:
			current_offset = dist
			if wait_time > 0.0:
				current_velocity = 0.0
				state = "wait_end"
				state_timer = wait_time
			else:
				state = "move_back"
	elif state == "move_back":
		var remaining := current_offset
		var step := _compute_step(remaining, delta)
		current_offset = maxf(0.0, current_offset - step)
		if current_offset <= 0.01:
			current_offset = 0.0
			if wait_time > 0.0:
				current_velocity = 0.0
				state = "wait_start"
				state_timer = wait_time
			else:
				state = "move_forward"

	# Fizik gövdesi sadece X ekseninde hareket eder; dikey salınım yalnızca görseldedir.
	# sync_to_physics açıkken tek Vector2 ataması gerekir (position.x ardından position.y yazmak X'i sıfırlar).
	position = Vector2(anchor.x + current_offset * dir, anchor.y)

func _compute_step(remaining: float, delta: float) -> float:
	if accel_time <= 0.0:
		current_velocity = move_speed
		return minf(remaining, move_speed * delta)
	var accel := move_speed / maxf(accel_time, 0.05)
	var brake_dist := (current_velocity * current_velocity) / (2.0 * accel)
	if remaining <= brake_dist + 2.0:
		current_velocity = maxf(24.0, current_velocity - accel * delta)
	else:
		current_velocity = minf(move_speed, current_velocity + accel * delta)
	return minf(remaining, current_velocity * delta)
