extends Label3D
class_name damageIndicator

var leftTime:float = 1

func setText(Rt:String)->void:
	text = Rt
	
func startTimer(Rtime:float = 1.0)->void:
	leftTime = Rtime
	
func _process(delta)->void:
	if leftTime <= 0: call_deferred("queue_free")
	set_position(position + Vector3(0, delta * 2, 0))
	leftTime -= delta
