extends CanvasLayer
class_name battleInterface
@export var battle:battleClass
@export var testactionmenuscene:Resource
@export var manager:battleManager

func _ready():
	manager = battle.manager

func selected(Rvojnik:vojnikClass):
	showActionMenu(Rvojnik)
	
func showActionMenu(Rvojnik:vojnikClass):
	var newmenu = testactionmenuscene.instantiate()
	##battle.viewportAssembly.getProjectedVector2(Rvojnik.position)
	
	add_child(newmenu)
	
	newmenu.manager = manager
	newmenu.battle = battle
	newmenu.interface = self
	newmenu.subjectVojnik = Rvojnik
	#newmenu.position = battle.viewportAssembly.getProjectedVector2(Rvojnik.position)
