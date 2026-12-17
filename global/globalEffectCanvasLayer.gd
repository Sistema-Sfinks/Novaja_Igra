extends CanvasLayer

@onready var fadeInScene:PackedScene = preload("uid://cr47lqjjs23ei")
@onready var fadeOutScene:PackedScene = preload("uid://fgrornwp1hvs")

func startFadeIn(timeReceived:float = 0.5)->void:
	var fadeInEffect = fadeInScene.instantiate()
	fadeInEffect.startFadeUntil(timeReceived)
	add_child(fadeInEffect)
	
func startFadeOut(timeReceived:float = 0.5)->void:
	var fadeOutEffect = fadeOutScene.instantiate()
	fadeOutEffect.startFadeUntil(timeReceived)
	add_child(fadeOutEffect)
