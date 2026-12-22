# 2. 클릭

## 원리
화면의 한 점은 3D에서는 카메라에서 뻗는 **선 하나**다. 그 선에 처음 닿는 영역을 찾으면 누른 것을 알 수 있다. 휠 이동에 쓰신 raycast와 같고, 충돌 레이어 번호만 다르다(병력 10번, 엄폐물 9번).

## 왜 이렇게
- **병력을 먼저, 없으면 엄폐물**: 적은 엄폐물 0.3 뒤에 서 있어서 한 번에 찾으면 늘 엄폐물이 먼저 맞는다. 두 번 나눠 쏘면 적을 누를 수 있다.
- **누가 앉은 엄폐물은 그 병력으로 친다**: 엄폐물 그림이 병력보다 넓어 가장자리를 누르기 쉽다.
- **선은 `near`부터 `far`까지**: 카메라 바로 앞 레이어는 화면에 안 보여도 선에는 맞는다. 안 보이는 아군이 눌리는 것을 막는다.
- **`_input`이 아니라 `_gui_input`**: 버튼이나 컷신이 위에 있으면 전장까지 클릭이 안 내려온다.
- **신호로 알림**: 화면은 "무엇이 눌렸다"까지만 알고, 그래서 무엇을 할지는 `battleManager`가 정한다.

## 쓰이는 곳
3단계의 이동(빈 엄폐물)과 사격(적), 나중에 튜토리얼의 "이걸 눌러야 넘어감".

## 정한 것 (12/23)
- **2-1. 누가 받나:** 가) `battleManager` (**결정**) / 나) 다른 곳. 지금 `battleManager`에 켜져 있는 옛 함수들은 새 구조에서 부르는 곳이 없거나 오류가 나서, 주석으로 내리고 새로 썼다. `tempDefeatBattle`은 패배 이벤트가 쓰므로 남겼다.

## 코드
> 통째로 바꿀 때는 `code/2_click/`에 이 단계까지 끝난 파일이 있습니다. 60cdddc 뒤로 그 파일을 고치셨으면 아래처럼 함수별로 붙이세요. 새 함수는 옛 코드를 묶은 `"""`보다 **위에** 넣어야 켜집니다.

### [battle.gd](code/2_click/battle/battle.gd)
**통째로 바꿀 함수:** `loadBattle`, `unloadBattle`
```gdscript
func loadBattle()->void:
	var triggers:Array[battleTriggerClass] = battlePack.triggers
	battlePack.detachTriggers()
	eventManager.attachTriggers(triggers)
	var cutScenes:Dictionary[StringName, cutSceneClass] = battlePack.cutScenes
	battlePack.detachCutScene()
	interface.attachCutScenes(cutScenes)
	interface.viewportAssembly.setCursor(battlePack.corridor.entrance)
	manager.begin(battlePack)
	interface.viewportAssembly.S_vojnikClicked.connect(manager.onVojnikClicked)
	interface.viewportAssembly.S_coverClicked.connect(manager.onCoverClicked)
	interface.viewportAssembly.S_nothingClicked.connect(manager.select.bind(null))
	eventManager.turnOn()

func unloadBattle()->void: ##여기에 Bmanager랑 Binterace등등 초기화하는 거 넣어야함
	eventManager.turnOff()
	eventManager.clearTrigger()
	interface.clearCutScene()
	manager.finish()
	interface.viewportAssembly.S_vojnikClicked.disconnect(manager.onVojnikClicked)
	interface.viewportAssembly.S_coverClicked.disconnect(manager.onCoverClicked)
	interface.viewportAssembly.S_nothingClicked.disconnect(manager.select.bind(null))
	battlePack.queue_free.call_deferred()
	battlePack = null
```

### [subViewportAssembly.gd](code/2_click/battle/battleClass/subViewportAssembly.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
const COVERMASK:int = 1<<8
const VOJNIKMASK:int = 1<<9
signal S_vojnikClicked(Rvojnik:vojnikClass)
signal S_coverClicked(Rcover:coverClass)
signal S_nothingClicked
```

**새 함수:** `_gui_input`, `click`, `pick`. 순서는 상관없습니다
```gdscript
func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		click(event.position)

func click(Rpos:Vector2)->void:
	var hit:Node = pick(Rpos, VOJNIKMASK)
	if hit == null:
		hit = pick(Rpos, COVERMASK)
	if hit is coverClass and hit.slot != null: ##누가 앉은 엄폐물을 누르면 그 병력을 누른 것으로
		hit = hit.slot
	if hit is vojnikClass:
		S_vojnikClicked.emit(hit)
	elif hit is coverClass:
		S_coverClicked.emit(hit)
	else:
		S_nothingClicked.emit()

func pick(Rpos:Vector2, Rmask:int)->Node:
	var from:Vector3 = camera.project_position(Rpos, camera.near)
	var to:Vector3 = camera.project_position(Rpos, camera.far)
	var query:PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to, Rmask)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var result:Dictionary = camera.get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		return null
	var node:Node = result.collider
	while node != null and not (node is vojnikClass or node is coverClass):
		node = node.get_parent()
	return node
```

### [battleManager.gd](code/2_click/battle/battleScenes/battleManager/battleManager.gd)
**윗부분을 통째로 새로 씁니다.** 옛 코드는 지우지 않고 아래에 주석으로 남겼습니다.
```gdscript
extends Node
class_name battleManager

const SELECTEDTINT:Color = Color(1.0, 0.95, 0.5)

var pack:battleClass
var playerFaction:factionClass
var selected:vojnikClass = null

func begin(Rpack:battleClass)->void: ##battle.gd의 loadBattle이 부름
	pack = Rpack
	playerFaction = pack.factions[pack.playerFactionKey]

func finish()->void: ##battle.gd의 unloadBattle이 부름
	selected = null
	pack = null

func onVojnikClicked(Rvojnik:vojnikClass)->void:
	if Rvojnik.faction == playerFaction:
		select(Rvojnik)

func onCoverClicked(Rcover:coverClass)->void:
	pass

func select(Rvojnik:vojnikClass)->void:
	selected = Rvojnik
	refreshTints()

func refreshTints()->void:
	for f in pack.factions.values():
		for i in f.vojniks:
			i.visual.setTint(SELECTEDTINT if i == selected else Color.WHITE)

func tempDefeatBattle()->void:
	get_parent().exitBattle()
```

### [coverClass.gd](code/2_click/battle/battleScenes/coverClass/coverClass.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
@onready var visual:visualCoverClass = $visualCoverClass
```

**새 함수:** `getLayer`. 순서는 상관없습니다
```gdscript
func getLayer()->layerClass:
	return get_parent()
```

### [visualCoverClass.gd](code/2_click/battle/battleScenes/coverClass/visualCoverClass.gd)
**새 함수:** `setTint`. 순서는 상관없습니다
```gdscript
func setTint(Rcolor:Color)->void:
	spriteBack.modulate = Rcolor
	spriteFront.modulate = Rcolor
```

### [vojnikClass.gd](code/2_click/battle/battleScenes/vojnikClass/vojnikClass.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
@onready var visual:visualizer = $visualizer
```

**새 함수:** `getLayer`. 순서는 상관없습니다
```gdscript
func getLayer()->layerClass:
	return cover.getLayer()
```

### [visualizer.gd](code/2_click/battle/visualizer.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
@onready var front:Sprite3D = $front
@onready var back:Sprite3D = $back
```

**새 함수:** `setTint`. 순서는 상관없습니다
```gdscript
func setTint(Rcolor:Color)->void:
	front.modulate = Rcolor
	back.modulate = Rcolor
```
