extends CanvasLayer
class_name battleInterface
@export var battle:battleClass
@export var actionmenuscene:Resource
@export var healthinspectorscene:Resource
@export var _manager:battleManager
@export var vojnikInterfaceContainer:GridContainer
@export var vojnikInterfaceButtonScene:PackedScene
@export var fieldInterfaceContainer:Container
@export var controlPanel:Container
@export var functionalControls:Container

func _ready() -> void:
	##manager = battle.manager
	print("manager(ready): ", _manager)
	##pass
	
func turnRolledTo(Rfac:factionClass):
	if (_manager.playerFaction == Rfac) :
		controlPanel.visible = true
	else: controlPanel.visible = false
	
func addVojnikInterface(Rvojnik:vojnikClass) -> void:
	var newInterface:vojnikInterfaceButton = vojnikInterfaceButtonScene.instantiate()
	vojnikInterfaceContainer.add_child(newInterface)
	newInterface.setInterface(self)
	newInterface.setVojnik(Rvojnik)

func selected(Rvojnik:vojnikClass) -> void:
	showActionMenu(Rvojnik)
	
func showActionMenu(Rvojnik:vojnikClass) -> void:
	var newmenu:actionMenu = actionmenuscene.instantiate()
	##battle.viewportAssembly.getProjectedVector2(Rvojnik.position)
	
	add_child(newmenu)
	
	newmenu.manager = _manager
	newmenu.battle = battle
	newmenu.interface = self
	newmenu.subjectVojnik = Rvojnik
	#newmenu.position = battle.viewportAssembly.getProjectedVector2(Rvojnik.position)
	newmenu.initialize()


func showHealthInspecter(Rvojnik:vojnikClass)->void:
	var newIns:healthInspector = healthinspectorscene.instantiate()
	##battle.viewportAssembly.getProjectedVector2(Rvojnik.position)
	
	add_child(newIns)
	
	newIns.battle = battle
	newIns.interface = self
	newIns.setVojnik(Rvojnik)
	#newmenu.position = battle.viewportAssembly.getProjectedVector2(Rvojnik.position)
	newIns.initialize()



func _on_roll_turn_button_button_down():
	_manager.rollTurn()
