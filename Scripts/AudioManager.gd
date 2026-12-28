# This script is an autoload, that can be accessed from any other script!

extends Node

@onready var jump_sfx = $JumpSfx
@onready var coin_pickup_sfx = $CoinPickup
@onready var death_sfx = $DeathSfx
@onready var respawn_sfx = $RespawnSfx
@onready var level_complete_sfx = $LevelCompleteSfx

@onready var enemy_hit_sfx = $EnemyHitSfx
@onready var footstep_sfx = $FootstepSfx

var harbor := AudioStreamPlayer.new()
var effects := {}

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	for key in ["focus","confirm","back","swish","stomp","splash","harbor"]:
		var sound := harbor if key=="harbor" else AudioStreamPlayer.new()
		sound.stream = load("res://Assets/Forsaken/SFX/"+key+".wav")
		sound.volume_db = -14 if key in ["harbor","focus"] else -8
		add_child(sound)
		effects[key]=sound
	if harbor.stream is AudioStreamWAV:
		harbor.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		harbor.stream.loop_end=harbor.stream.data.size()/2

func fx(key:String):
	effects[key].play()
