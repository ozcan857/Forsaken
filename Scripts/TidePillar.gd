@tool
extends AnimatableBody2D
const Stone=preload("res://Scripts/TempleStone.gd")
@export var top:float
@export var fragile:=false
const GRACE=.66
enum State {HIDDEN,RISING,READY,CRACKING,SINKING}
var state=State.HIDDEN
var timer:=0.0
@onready var player=get_node("../Player")

func _ready():
	if not Engine.is_editor_hint():$Deck.disabled=true

func awaken(wait:float):
	state=State.RISING
	timer=-wait

func reset_pillar():
	state=State.HIDDEN
	position.y=665
	$Deck.disabled=true
	queue_redraw()

func _physics_process(delta):
	if Engine.is_editor_hint() or state==State.HIDDEN:return
	timer+=delta
	match state:
		State.RISING:
			if timer<0:return
			var t=minf(1,timer/.52)
			position.y=lerpf(665,top,1-pow(1-t,3))
			if t>=1:
				$Deck.disabled=false
				state=State.READY
		State.READY:
			if not fragile or not player.is_on_floor():return
			if absf(player.position.x-position.x)<88 and absf(player.position.y-top)<4:
				timer=0
				state=State.CRACKING
		State.CRACKING:
			if timer>=GRACE:
				$Deck.disabled=true
				state=State.SINKING
				timer=0
		State.SINKING:
			position.y=lerpf(top,665,minf(1,timer/.43)**2)
			if timer>=.43:reset_pillar()
	queue_redraw()

func _draw():
	var half=64 if fragile else 96
	Stone.blocks(self,-half,0,half*2)
	if fragile:
		var c=Color("ff754b") if state==State.CRACKING else Color("efb261")
		for side in [-1,1]:
			draw_polyline([Vector2(side*24,1),Vector2(side*37,24),Vector2(side*26,36),Vector2(side*40,65)],c,3)
		var width=116*maxf(0,1-timer/GRACE) if state==State.CRACKING else 116.0
		draw_rect(Rect2(-58,6,116,7),Color("0a1b27"))
		draw_rect(Rect2(-width*.5,6,width,7),c)
	if position.y<535:
		draw_rect(Rect2(-half,536-position.y,half*2,200),Color("102d43cf"))
		draw_rect(Rect2(-half,536-position.y,half*2,3),Color("569e9f"))
