extends Node

const worldUid = "uid://btnjcxdi2infe"
var world:Node2D

func _ready():
	var worldScene = preload(worldUid)
	world = worldScene.instantiate()
	add_child(world) 
