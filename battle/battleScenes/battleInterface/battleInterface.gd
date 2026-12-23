extends CanvasLayer
class_name battleInterface

@onready var viewportAssembly:subViewportAssembly = $"%subViewportAssembly"

@onready var vojnikInterfaceButtonScene:PackedScene = preload("uid://dkgmv3ijqbs1a")
@onready var actionMenu:actionMenuClass = $"%actionMenu"
@onready var healthInspector:healthInspectorClass = $"%healthInspector"
@onready var vojnikInterfaceContainer:GridContainer = $"%vojnikInterfaceBoard"
@onready var fieldInterfaceContainer:Container = $"%conversationAndEffect"
@onready var controlPanel:Container = $"%controlPanel"
@onready var functionalControls:Container = $"%functionalControls"
@onready var battlePauseMenu:Control = $"%battlePauseMenu"
@onready var testEndWindow:Control = $"%testEndWindow"


var cutScenes:Dictionary[StringName, cutSceneClass]

func _on_roll_turn_button_button_down():
	get_parent().manager.rollTurn()


var hud:battleHudClass = null

func showHud(Rmanager:battleManager)->void: ##씬의 옛 판과 단추는 지우지 않고 숨기기만 함
	for i in [$level1, $level2, $forMiniMap, $pause]:
		i.visible = false
	viewportAssembly.position.y = -battleHudClass.RAISE
	hud = battleHudClass.new()
	add_child(hud)
	move_child(hud, viewportAssembly.get_index() + 1) ##컷신, 멈춤 창보다 아래
	hud.setup(self, Rmanager)

func _on_exit_pressed():
	#_manager.rootBattle.exitBattle()
	battlePauseMenu.visible = true


func showEndWindow()->void:
	testEndWindow.visible = true
	
func attachCutScenes(Rc:Dictionary[StringName, cutSceneClass])->void:
	for i in Rc:
		cutScenes[i] = Rc[i]
		add_child(Rc[i])
		Rc[i].visible = false
func clearCutScene()->void:
	for i in cutScenes: ##끝난 컷신은 스스로 사라지므로 남은 것만 치움
		if is_instance_valid(cutScenes[i]):
			cutScenes[i].queue_free()
	cutScenes.clear()
	
func playCutScene(Rname:StringName)->void:
	cutScenes[Rname].visible = true
	cutScenes[Rname].playCutScene()
	
var minimap:minimapClass = null

func makeMinimapWith(Rcorr:corridorClass)->void:
	clearMinimap()
	minimap = minimapClass.new()
	hud.minimapSpot.add_child(minimap)
	minimap.setup(Rcorr, viewportAssembly)
	minimap.support = hud.manager.support

func clearMinimap()->void:
	if minimap != null:
		minimap.queue_free()
		minimap = null

"""
var bakedVojniksControlAreas:Dictionary[vojnikClass, vojnikControlArea]

func _ready() -> void:
	##manager = battle.manager
	print("manager(ready): ", _manager)
	##pass
	
func turnRolledTo(Rfac:factionClass):
	if (_manager.playerFaction == Rfac) :
		controlPanel.visible = true
	else: controlPanel.visible = false
	
func projectVojnikBoxShape(Rvojnik:vojnikClass, Rcam:Camera3D)->PackedVector2Array:
	##일단 모르겠어서 복붙함
	var box:BoxShape3D = Rvojnik.visual.area.collisionShape.shape
	var t:Transform3D = Rvojnik.visual.area.collisionShape.global_transform
	var h:Vector3 = box.size / 2.0
	
	var screen_points = PackedVector2Array()
	for x in [-h.x, h.x]:
		for y in [-h.y, h.y]:
			for z in [-h.z, h.z]:
				var world_pos = t * Vector3(x, y, z)
				if Rcam.is_position_behind(world_pos):
					continue
				screen_points.append(Rcam.unproject_position(world_pos))

	if screen_points.size() < 3:
		return PackedVector2Array()
	return Geometry2D.convex_hull(screen_points)
	
func disableAllVojniksControlAreas()->void:
	for i in bakedVojniksControlAreas:
		bakedVojniksControlAreas[i].visible = false

func bakeVojniksControlAreas()->void:
	var dir:int
	var VA:subViewportAssembly = battle.viewportAssembly
	if VA.isCameraDirectionFlipped:
		dir = -1
	else: dir = 1
	disableAllVojniksControlAreas()
	var startIDX:int = VA.currentLayer.layerNum
	var endIDX:int = startIDX + dir * Global.GFCR.VojniksControlAreasRenderDistance
	if VA.currentLayer.corridor.layers.size() <= endIDX:
		endIDX = VA.currentLayer.corridor.layers.size() - 1
	if endIDX < 0: endIDX = 0
	for i in range(endIDX, startIDX + dir * -1, dir * -1):
		for j in VA.currentLayer.corridor.layers[i].vojniks:
			##떔빵
			if j == null: continue
			var theControl:vojnikControlArea
			if not bakedVojniksControlAreas.has(j):
				theControl = vojnikControlArea.new()
				theControl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT) ##이거 안하면(size가 0이면) _has_point자체를 안함
				theControl.mouse_filter = Control.MOUSE_FILTER_STOP
				theControl.Myvojnik = j
				theControl.interface = self
				functionalControls.add_child(theControl)
				bakedVojniksControlAreas.set(j, theControl)
			else: theControl = bakedVojniksControlAreas[j]
			##카메라에 투영해서 모양 받아옴 ##일단복붙
			theControl.setPolygon(projectVojnikBoxShape(j, VA.camera))
			theControl.move_to_front()
			theControl.visible = true
			
func removeVojnikControlArea(Rvojnik:vojnikClass)->void:
	bakedVojniksControlAreas[Rvojnik].call_deferred("queue_free") ##만약 이거랑 관련해서 버그나면 vojnik이 먼저 free돼서일것
	bakedVojniksControlAreas.erase(Rvojnik)
	
func addVojnikInterface(Rvojnik:vojnikClass) -> void:
	var newInterface:vojnikInterfaceButton = vojnikInterfaceButtonScene.instantiate()
	vojnikInterfaceContainer.add_child(newInterface)
	newInterface.setInterface(self)
	newInterface.setVojnik(Rvojnik)
	Rvojnik.MyInterface = newInterface
	newInterface.updateAP()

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


func showHealthInspecter(Rvojnik:vojnikClass)->healthInspector:
	var newIns:healthInspector = healthinspectorscene.instantiate()
	##battle.viewportAssembly.getProjectedVector2(Rvojnik.position)
	
	add_child(newIns)
	
	newIns.battle = battle
	newIns.interface = self
	newIns.setVojnik(Rvojnik)
	#newmenu.position = battle.viewportAssembly.getProjectedVector2(Rvojnik.position)
	newIns.initialize()
	return newIns



"""
