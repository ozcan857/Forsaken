@tool
extends Node2D
const Stone=preload("res://Scripts/TempleStone.gd")
func _draw():
	for slab in [[3200,448,576],[4224,320,256],[4608,384,576],[5312,320,256],[9472,448,576],[11136,320,768]]:
		Stone.blocks(self,slab[0],slab[1],slab[2])
