extends Control

var elapsedTime:float = 0
var timeUntilEnd:float = 0.5
var isStarted:bool = false
var colorVar:Color = Color(0, 0, 0, 1)

func startFadeUntil(timeReceived)->void:
	print("fadeOutStart")
	$ColorRect.set_color(Color(0, 0, 0, 1))
	timeUntilEnd = timeReceived
	isStarted = true
func _process(delta)->void:
	##var colordebug = $ColorRect.get_color()
	if isStarted:
		if elapsedTime >= timeUntilEnd:
			print("fadeOutEnd")
			self.queue_free()
		var changeAmount = delta / (timeUntilEnd - elapsedTime)
		colorVar = Color(0, 0, 0, colorVar.a - changeAmount)
		$ColorRect.set_color(colorVar)
		elapsedTime += delta
