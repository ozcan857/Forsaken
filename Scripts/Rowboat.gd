extends "res://Scripts/ForsakenBoat.gd"

var rowing:=false
var stroke:=0.0
var grounded:=true

func _ready():
	super()
	sync_to_physics=false
	sprite_base_y=20
	boat_sprite.position.y=sprite_base_y
	$DeckCollision.position.y=38
	z_index=2
	boat_sprite.show_behind_parent=true

func reset_boat():
	position=anchor
	current_velocity=0
	rowing=false
	grounded=true

func row(axis:float,delta:float):
	current_velocity=move_toward(current_velocity,axis*move_speed,delta*(920 if axis else 1400))
	position.x=clampf(position.x+current_velocity*delta,anchor.x,anchor.x+travel_distance)
	if at_shore() or position.x<=anchor.x:current_velocity=0

func at_shore():
	return position.x>=anchor.x+travel_distance-.1

func _physics_process(delta:float):
	bob_clock+=delta
	stroke+=delta*absf(current_velocity)*.026
	boat_sprite.position.y=sprite_base_y+sin(bob_clock*3)*1.6
	queue_redraw()

func _draw():
	if rowing and grounded:
		var hand=Vector2(10 if current_velocity>=0 else -10,-11)
		var blade=Vector2(6+sin(stroke)*52,48+cos(stroke)*10)
		draw_line(hand,blade,Color("332326"),9)
		draw_line(hand,blade,Color("deac6a"),5)
		draw_line(hand.lerp(blade,.76),blade,Color("9e603e"),12)
	for i in 8:
		var t=fposmod(bob_clock*1.6+i*.13,1)
		var x=(-69-t*(24+absf(current_velocity)*.28))*signf(current_velocity) if absf(current_velocity)>1 else -85+i*21
		draw_rect(Rect2(x,46+sin(i*7+t*4)*6,18,3),Color(Color("abede2"),1-t))
