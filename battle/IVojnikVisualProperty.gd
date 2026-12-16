extends IVisualProperty
class_name IVojnikVisualProperty

func playAttack()->void:
	visualNode.playOnce(Global.vojnikAnimStates.ATTACK)
	
func playMove()->void:
	visualNode.playOnce(Global.vojnikAnimStates.MOVE)
