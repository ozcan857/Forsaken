@tool
extends Node2D

const WATER_REMAINS := preload("res://Assets/Forsaken/water_remains.png")
const TRAP_REMAINS := preload("res://Assets/Forsaken/trap_remains.png")

# Her aşama tek başına görüntülenebilir; style_stage görsel katmanları belirler.
@export_range(0,6) var style_stage := 6
@export var level_number := 1
@export var scene_baked := false
var tentacles: Array = []
var checkpoint_score := 0
var background: TextureRect
var death_remains: Sprite2D

func _enter_tree():
	if Engine.is_editor_hint(): return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--stage="): style_stage = int(arg.trim_prefix("--stage="))
	checkpoint_score = GameManager.score

func _ready():
	if Engine.is_editor_hint():
		if has_node("EditorBackground"): $EditorBackground.show()
		return
	if has_node("EditorBackground"): $EditorBackground.hide()
	GameManager.level_start_score = checkpoint_score
	GameManager.current_level = level_number
	$Player.remains_requested.connect(_show_death_remains)
	var traps := get_node_or_null("Level/Traps") as TileMapLayer
	if traps:
		# Keep collision RIDs per trap tile so the remains land on the tile that was hit.
		traps.physics_quadrant_size = 1
	if scene_baked:
		bind_baked_scene()
		return
	if style_stage >= 1: add_background()
	if style_stage >= 2: replace_tiles()
	if style_stage >= 3: replace_props()
	if style_stage >= 4: add_hazards()
	# Son bölüm de bitirilebilir; puan toplamak çıkış için şart değildir.
	if style_stage >= 6 and level_number == 3 and not has_node("LevelFinishDoor"):
		var door := preload("res://Scenes/Prefabs/LevelFinishDoor.tscn").instantiate()
		door.name = "LevelFinishDoor"
		door.position = Vector2(5008,400)
		add_child(door)
		style_door(door)

func add_background():
	var layer := CanvasLayer.new()
	layer.layer = -100
	layer.name = "ForsakenBackground"
	add_child(layer)
	background = TextureRect.new()
	background.texture = load("res://Assets/Forsaken/harbor.png")
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(background)
	for node in find_children("*","Sprite2D",true,false):
		if node.texture and "CloudTexture" in node.texture.resource_path: node.hide()
	var ui := get_node_or_null("TutorialText")
	if ui: ui.hide()

func replace_tiles():
	for decor in find_children("Grass*","Sprite2D",true,false):
		decor.hide()
	for path in ["Level/Ground","Level/Traps"]:
		var map: TileMapLayer = get_node_or_null(path)
		if not map: continue
		map.tile_set = map.tile_set.duplicate(true)
		for i in map.tile_set.get_source_count():
			var source = map.tile_set.get_source(map.tile_set.get_source_id(i))
			if source is TileSetAtlasSource:
				source.texture = load("res://Assets/Forsaken/coast_tileset.png")

func replace_props():
	for coin in get_node("Coins").get_children():
		var sprite: Sprite2D = coin.get_node("Sprite2D")
		sprite.texture = load("res://Assets/Forsaken/coin.png")
		sprite.region_enabled = false
		sprite.scale = Vector2.ONE * 0.65
	var door := get_node_or_null("LevelFinishDoor")
	if door: style_door(door)

func style_door(door: Node):
	var sprite: Sprite2D = door.get_node("Sprite2D")
	sprite.texture = load("res://Assets/Forsaken/door.png")
	sprite.region_enabled = false
	sprite.scale = Vector2(1.5,1.5)

func add_hazards():
	var ground: TileMapLayer = get_node("Level/Ground")
	add_sea()
	# Su karoları sadece görsel; altlarındaki alan oyuncuyu başlangıca döndürür.
	for cell in ground.get_used_cells():
		if ground.get_cell_atlas_coords(cell) != Vector2i(0, 1): continue
		var water := Area2D.new()
		water.collision_layer = 0
		water.collision_mask = 1
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(64,160)
		shape.shape = rect
		water.position = ground.map_to_local(cell) + Vector2(0,105)
		water.add_child(shape)
		ground.add_child(water)
		water.body_entered.connect(_on_water_body_entered)

func add_sea():
	var sea_y := 536.0 if level_number == 1 else 456.0
	var sea := Node2D.new()
	sea.name = "Sea"
	sea.z_index = -3
	add_child(sea)
	var fill := Polygon2D.new()
	fill.polygon = PackedVector2Array([Vector2(-64,sea_y+64),Vector2(5300,sea_y+64),Vector2(5300,1100),Vector2(-64,1100)])
	fill.color = Color("173d49")
	sea.add_child(fill)
	for i in range(-1,83):
		var surface := Sprite2D.new()
		surface.texture = load("res://Assets/Forsaken/water.png")
		surface.centered = false
		surface.position = Vector2(i*64,sea_y)
		sea.add_child(surface)
	var death := Area2D.new()
	death.collision_layer = 0
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(5500,200)
	shape.shape = rectangle
	death.position = Vector2(2600,sea_y+112)
	death.add_child(shape)
	add_child(death)
	death.body_entered.connect(_on_water_body_entered)

func _physics_process(_delta):
	if Engine.is_editor_hint(): return
	if style_stage >= 4:
		var player = get_node("Player")
		if player.position.y > 780 and player.movement_enabled:
			player.death_tween()

# Kalıcı sahnedeki düğümleri kullan; aynı nesneleri yeniden üretme.
func bind_baked_scene():
	background = get_node("ForsakenBackground/Harbor")
	tentacles.clear()
	for node in get_children():
		if node.name.begins_with("Tentacle"): tentacles.append(node)
	for node in find_children("*","Area2D",true,false):
		if node.get_meta("water_hazard",false):
			node.body_entered.connect(_on_water_body_entered)
	var monster := get_node_or_null("UnderwaterOctopus")
	if monster:
		var initial_x: float = monster.position.x
		var tween := create_tween().set_loops()
		tween.tween_property(monster,"position:x",initial_x+100,4.0)
		tween.tween_callback(func():monster.flip_h = true)
		tween.tween_property(monster,"position:x",initial_x-100,6.0)
		tween.tween_callback(func():monster.flip_h = false)

func _on_water_body_entered(body):
	if body.is_in_group("Player") and body.movement_enabled:
		AudioManager.fx("splash")
		var surface := get_node_or_null("Sea/SeaSurface") as Node2D
		var surface_y := surface.global_position.y if surface else to_global(
			Vector2(0, 536.0 if level_number == 1 else 456.0)).y
		body.death_tween(&"water", Vector2(body.global_position.x, surface_y + 7.0))

func _show_death_remains(kind: StringName, location: Vector2):
	if is_instance_valid(death_remains):
		remove_child(death_remains)
		death_remains.queue_free()
	var marker := Sprite2D.new()
	death_remains = marker
	marker.name = "DeathRemains"
	marker.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	marker.texture = WATER_REMAINS if kind == &"water" else TRAP_REMAINS
	marker.offset.y = -7.0 if kind == &"water" else -marker.texture.get_height() * 0.5
	marker.modulate.a = 0.0
	add_child(marker)
	marker.global_position = location
	var reveal := marker.create_tween()
	reveal.tween_interval(0.15)
	reveal.tween_property(marker, "modulate:a", 1.0, 0.12)
	if kind == &"water":
		var bob := marker.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		bob.tween_property(marker, "position:y", marker.position.y - 3.0, 0.65)
		bob.tween_property(marker, "position:y", marker.position.y, 0.65)
