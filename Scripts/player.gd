extends CharacterBody2D

signal remains_requested(kind: StringName, location: Vector2)

# --------- VARIABLES ---------- #

@export var move_speed : float = 400
@export var jump_force : float = 650
@export var gravity : float = 30
@export var max_jump_count : int = 2
var jump_count : int = 2

@export_group("Toggle Functions") # Double jump feature is disable by default (Can be toggled from inspector)
@export var double_jump : = false

@export_group("Combat")
@export var stomp_bounce : float = 450 # Düşmanın üstüne basınca zıplama gücü
@export var attack_duration : float = 0.15 # Vuruş kutusunun açık kaldığı süre
@export var attack_cooldown : float = 0.3 # İki vuruş arası bekleme

var facing : int = 1
var can_attack : bool = true
var is_attacking : bool = false
var attack_serial := 0
var attack_tween: Tween

var is_grounded : bool = false
var movement_enabled : bool = true

@onready var player_sprite = $AnimatedSprite2D
@onready var spawn_point = %SpawnPoint
@onready var particle_trails = $ParticleTrails
@onready var death_particles = $DeathParticles
@onready var attack_area = $AttackArea
@onready var attack_shape = $AttackArea/CollisionShape2D

# --------- BUILT-IN FUNCTIONS ---------- #

func _ready():
	player_sprite.frame_changed.connect(_on_player_frame_changed)
	$Collision.body_shape_entered.connect(_on_collision_body_shape_entered)

func _physics_process(_delta):
	movement()
	handle_attack()

func _process(_delta):
	player_animations()
	flip_player()
	
# --------- CUSTOM FUNCTIONS ---------- #

# <-- Player Movement Code -->
func movement():
	# Gravity
	if !is_on_floor():
		velocity.y += gravity
	elif is_on_floor():
		jump_count = max_jump_count
	
	handle_jumping()
	
	# Move Player
	var inputAxis = 0.0
	if movement_enabled:
		inputAxis = Input.get_axis("ui_left", "ui_right")
	velocity.x = inputAxis * move_speed
	move_and_slide()

# <-- Player Attack Code -->
func handle_attack():
	if Input.is_action_just_pressed("Attack") and movement_enabled and can_attack:
		attack()

# Önündeki alana vurur (J veya X tuşu). Vuruş kutusuna giren düşman yok edilir.
func attack():
	if not movement_enabled or not can_attack: return
	AudioManager.fx("swish")
	attack_serial += 1
	var serial := attack_serial
	can_attack = false
	attack_shape.position.x = abs(attack_shape.position.x) * facing
	attack_area.monitoring = true
	is_attacking = true # player_animations() bu sırada "Jump" karesini (kolu havada poz) gösterir
	attack_lunge()

	await get_tree().create_timer(attack_duration, false).timeout
	if serial != attack_serial: return
	attack_area.monitoring = false
	is_attacking = false
	await get_tree().create_timer(attack_cooldown, false).timeout
	if serial != attack_serial: return
	can_attack = true

# Vururken karakter öne doğru hafifçe atılır ve geri döner
func attack_lunge():
	var tween = create_tween()
	attack_tween = tween
	tween.tween_property(player_sprite, "position:x", 14.0 * facing, attack_duration * 0.5)
	tween.tween_property(player_sprite, "position:x", 0.0, attack_duration * 0.5)

# Handles jumping functionality (double jump or single jump, can be toggled from inspector)
func handle_jumping():
	if Input.is_action_just_pressed("Jump") and movement_enabled:
		if is_on_floor() and !double_jump:
			jump()
		elif double_jump and jump_count > 0:
			jump()
			jump_count -= 1

# Player jump
func jump():
	jump_tween()
	AudioManager.jump_sfx.play()
	velocity.y = -jump_force

# Handle Player Animations
func player_animations():
	particle_trails.emitting = false
	
	# Vuruş sırasında Jump karesi (kolu havada) vuruş pozu olarak kullanılır
	if is_attacking:
		player_sprite.play("Jump")
		return
	
	if is_on_floor():
		if abs(velocity.x) > 0:
			particle_trails.emitting = true
			player_sprite.play("Walk", 1.5)
		else:
			player_sprite.play("Idle")
	else:
		player_sprite.play("Jump")

# Play one contact sound on the second frame of each Walk cycle.
func _on_player_frame_changed():
	if player_sprite.animation != &"Walk" or player_sprite.frame != 1:
		return
	if movement_enabled and not is_attacking and is_on_floor() and absf(get_real_velocity().x) > 1.0:
		AudioManager.footstep_sfx.play()

# Flip player sprite based on X velocity
func flip_player():
	if velocity.x < 0: 
		player_sprite.flip_h = true
		facing = -1
	elif velocity.x > 0:
		player_sprite.flip_h = false
		facing = 1

# Tween Animations
func death_tween(remains_kind: StringName = &"", remains_location: Vector2 = Vector2.ZERO):
	if not movement_enabled: return
	attack_serial += 1
	is_attacking = false
	can_attack = true
	attack_area.set_deferred("monitoring", false)
	if attack_tween and attack_tween.is_valid(): attack_tween.kill()
	player_sprite.position.x = 0.0
	movement_enabled = false
	if remains_kind != &"":
		remains_requested.emit(remains_kind, remains_location)
	var tween = create_tween()
	tween.tween_property(player_sprite, "scale", Vector2.ZERO, 0.15)
	tween.parallel().tween_property(player_sprite, "position", Vector2.ZERO, 0.15)
	await tween.finished
	global_position = spawn_point.global_position
	await get_tree().create_timer(0.3).timeout
	movement_enabled = true
	AudioManager.respawn_sfx.play()
	respawn_tween()

func respawn_tween():
	var tween = create_tween()
	tween.stop(); tween.play()
	tween.tween_property(player_sprite, "scale", Vector2.ONE, 0.15) 
	tween.parallel().tween_property(player_sprite, "position", Vector2(0,-48), 0.15)

func jump_tween():
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(0.7, 1.4), 0.1)
	tween.tween_property(self, "scale", Vector2.ONE, 0.1)

# --------- SIGNALS ---------- #

# Reset the player's position to the current level spawn point if collided with any trap
func _on_collision_body_entered(body):
	if body is TileMapLayer:
		return
	# Düşmanın üstüne düşerek basıldıysa düşman ölür, oyuncu zıplar
	if body.is_in_group("Enemy") and body.has_method("take_hit") and not body.is_dead:
		if velocity.y > 0 and global_position.y < body.global_position.y - 20:
			body.take_hit(0)
			AudioManager.fx("stomp")
			velocity.y = -stomp_bounce
			jump_count = max_jump_count
			return
	if body.is_in_group("Traps"):
		AudioManager.death_sfx.play()
		death_particles.emitting = true
		death_tween()

func _on_collision_body_shape_entered(body_rid: RID, body: Node2D,
		_body_shape_index: int, _local_shape_index: int):
	if not movement_enabled or not (body is TileMapLayer and body.is_in_group("Traps")):
		return
	var traps := body as TileMapLayer
	var cell := traps.get_coords_for_body_rid(body_rid)
	var half_tile := Vector2(traps.tile_set.tile_size) * 0.5
	var tile_center := traps.map_to_local(cell)
	var player_x := traps.to_local(global_position).x
	var contact := Vector2(clampf(player_x, tile_center.x - half_tile.x, tile_center.x + half_tile.x),
		tile_center.y + half_tile.y)
	AudioManager.death_sfx.play()
	death_particles.emitting = true
	death_tween(&"trap", traps.to_global(contact))

# Vuruş kutusuna giren düşmana hasar ver
func _on_attack_area_body_entered(body):
	if body.is_in_group("Enemy") and body.has_method("take_hit"):
		body.take_hit(facing)
