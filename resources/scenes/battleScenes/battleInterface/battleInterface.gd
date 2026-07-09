extends CanvasLayer
class_name battleInterface
@export var battle:battleClass
var manager:battleManager

func _ready():
	manager = battle.manager

func selected(Rvojnik:vojnikClass):
	showActionMenu(Rvojnik)
	
func showActionMenu(Rvojnik:vojnikClass):
	pass##battle.viewportAssembly.getProjectedVector2(Rvojnik.position)
