extends CanvasLayer
class_name battleInterface
@export var battle:battleClass
@export var testactionmenuscene:Resource
@export var _manager:battleManager
@export var vojnikInterfaceContainer:GridContainer
@export var vojnikInterfaceButtonScene:PackedScene

func _ready():
	##manager = battle.manager
	print("manager(ready): ", _manager)
	##pass
	
func addVojnikInterface(Rvojnik:vojnikClass):
	var newInterface:vojnikInterfaceButton = vojnikInterfaceButtonScene.instantiate()
	vojnikInterfaceContainer.add_child(newInterface)
	newInterface.setInterface(self)
	newInterface.setVojnik(Rvojnik)

func selected(Rvojnik:vojnikClass):
	showActionMenu(Rvojnik)
	
func showActionMenu(Rvojnik:vojnikClass):
	var newmenu = testactionmenuscene.instantiate()
	##battle.viewportAssembly.getProjectedVector2(Rvojnik.position)
	
	add_child(newmenu)
	
	newmenu.manager = _manager
	newmenu.battle = battle
	newmenu.interface = self
	newmenu.subjectVojnik = Rvojnik
	#newmenu.position = battle.viewportAssembly.getProjectedVector2(Rvojnik.position)
