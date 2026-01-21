extends CanvasLayer

const fadeInUid = "uid://cr47lqjjs23ei"
const fadeOutUid = "uid://fgrornwp1hvs"

func startFadeIn(timeReceived):
	var fadeInScene = preload(fadeInUid)
	var fadeInEffect = fadeInScene.instantiate()
	fadeInEffect.startFadeUntil(timeReceived)
	add_child(fadeInEffect)
	
func startFadeOut(timeReceived):
	var fadeOutScene = preload(fadeOutUid)
	var fadeOutEffect = fadeOutScene.instantiate()
	fadeOutEffect.startFadeUntil(timeReceived)
	add_child(fadeOutEffect)
