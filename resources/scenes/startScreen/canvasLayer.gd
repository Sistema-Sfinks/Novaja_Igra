extends CanvasLayer

func startFadeIn(timeReceived):
	var fadeInScene = preload("uid://cr47lqjjs23ei")
	var fadeInEffect = fadeInScene.instantiate()
	fadeInEffect.startFadeUntil(timeReceived)
	add_child(fadeInEffect)
	
func startFadeOut(timeReceived):
	var fadeOutScene = preload("uid://fgrornwp1hvs")
	var fadeOutEffect = fadeOutScene.instantiate()
	fadeOutEffect.startFadeUntil(timeReceived)
	add_child(fadeOutEffect)
