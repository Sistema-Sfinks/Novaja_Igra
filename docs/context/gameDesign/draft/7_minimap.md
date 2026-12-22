# 7. 미니맵

## 원리
레이어의 x와 z만 뽑으면 위에서 본 지도가 된다. 모든 점을 감싸는 네모를 구하고, 그 네모가 칸에 들어오도록 배율 하나를 정해 옮겨 그린다. 앞(−z)이 위로 간다.

## 왜 이렇게
- **매 프레임 다시 그림**: 점이 열 개도 안 되어 부담이 없다. 대신 병력이 움직일 때마다 "다시 그려"라고 알리는 코드가 필요 없다.
- **값을 따로 저장 안 함**: 사람 수는 `cover.slot`, 겨눔은 `plan`, 지금 위치는 `layerCursor`를 그때그때 읽는다. 어긋날 수가 없다.
- **누르기는 `setCursor`만**: 휠로 옮길 때와 같은 함수라 카메라 쪽은 안 고친다.
- **비워 두신 `makeMinimapWith`와 `miniMapPlacement`를 그대로 씀**: 씬을 안 고친다.

## 쓰이는 곳
| 표시 | 뜻 |
|---|---|
| 흰 테두리와 짧은 선 | 지금 보는 레이어와 방향 |
| 왼쪽 파란 숫자 / 오른쪽 빨간 숫자 | 아군 / 적 수 |
| 붉은 점 | 겨눈 적이 있음 |

나중에 BTR로 쏠 레이어도 여기서 고른다.

## 정할 것
없음. 뒤에 어두운 판을 깔지는 고도에서 보고 정하면 된다.

## 코드
> 통째로 바꿀 때는 `code/7_minimap/`에 이 단계까지 끝난 파일이 있습니다. 60cdddc 뒤로 그 파일을 고치셨으면 아래처럼 함수별로 붙이세요. 새 함수는 옛 코드를 묶은 `"""`보다 **위에** 넣어야 켜집니다.

### [battle.gd](code/7_minimap/battle/battle.gd)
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
	interface.makeMinimapWith(battlePack.corridor)
	manager.S_turnStarted.connect(interface.showTurn)
	interface.showTurn(1)
	interface.viewportAssembly.S_vojnikClicked.connect(manager.onVojnikClicked)
	interface.viewportAssembly.S_coverClicked.connect(manager.onCoverClicked)
	interface.viewportAssembly.S_nothingClicked.connect(manager.select.bind(null))
	eventManager.turnOn()

func unloadBattle()->void: ##여기에 Bmanager랑 Binterace등등 초기화하는 거 넣어야함
	eventManager.turnOff()
	eventManager.clearTrigger()
	interface.clearCutScene()
	manager.finish()
	interface.clearMinimap()
	manager.S_turnStarted.disconnect(interface.showTurn)
	interface.viewportAssembly.S_vojnikClicked.disconnect(manager.onVojnikClicked)
	interface.viewportAssembly.S_coverClicked.disconnect(manager.onCoverClicked)
	interface.viewportAssembly.S_nothingClicked.disconnect(manager.select.bind(null))
	battlePack.queue_free.call_deferred()
	battlePack = null
```

### [battleInterface.gd](code/7_minimap/battle/battleScenes/battleInterface/battleInterface.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
var minimap:minimapClass = null
```

**통째로 바꿀 함수:** `makeMinimapWith`
```gdscript
func makeMinimapWith(Rcorr:corridorClass)->void:
	clearMinimap()
	minimap = minimapClass.new()
	$forMiniMap/HBoxContainer/miniMapPlacement.add_child(minimap)
	minimap.setup(Rcorr, viewportAssembly)
```

**새 함수:** `clearMinimap`. 순서는 상관없습니다
```gdscript
func clearMinimap()->void:
	if minimap != null:
		minimap.queue_free()
		minimap = null
```

### [minimapClass.gd](code/7_minimap/battle/battleScenes/battleInterface/minimapClass.gd)
**새 파일.** 위치는 `battle/battleScenes/battleInterface/minimapClass.gd`
```gdscript
extends Control
class_name minimapClass ##점 = 레이어, 선 = junctions. 누르면 카메라가 그리로 감

const MARGIN:float = 28
const DOTSIZE:float = 9
const CLICKSIZE:float = 22
const LINECOLOR:Color = Color(0.7, 0.7, 0.7, 0.7)
const DOTCOLOR:Color = Color(0.85, 0.85, 0.85)
const AIMCOLOR:Color = Color(0.95, 0.25, 0.2) ##여기 겨눈 적이 있음
const ALLYCOLOR:Color = Color(0.5, 0.75, 1.0)
const ENEMYCOLOR:Color = Color(1.0, 0.5, 0.45)

var assembly:subViewportAssembly
var layers:Array[layerClass]
var center:Vector2 ##지도 한가운데(월드 x, z)
var ratio:float = 1 ##월드 1이 화면에서 몇 픽셀

func setup(Rcorridor:corridorClass, Rassembly:subViewportAssembly)->void:
	assembly = Rassembly
	layers.assign(Rcorridor.layers.values())
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fit()

func fit()->void: ##모든 점이 들어오게 배율을 정함. 가로세로 비율은 그대로
	var box:Rect2 = Rect2(flat(layers[0]), Vector2.ZERO)
	for i in layers:
		box = box.expand(flat(i))
	center = box.get_center()
	var room:Vector2 = size - Vector2.ONE * MARGIN * 2
	ratio = minf(room.x / maxf(box.size.x, 1), room.y / maxf(box.size.y, 1))

func flat(Rlayer:layerClass)->Vector2:
	return Vector2(Rlayer.position.x, Rlayer.position.z) ##앞(-z)이 위로 감

func dotOf(Rlayer:layerClass)->Vector2:
	return size / 2 + (flat(Rlayer) - center) * ratio

func _process(_delta:float)->void:
	queue_redraw()

func _draw()->void:
	fit()
	for i in layers:
		for j in i.junctions:
			draw_line(dotOf(i), dotOf(j), LINECOLOR, 2)
	for i in layers:
		drawLayer(i)

func drawLayer(Rlayer:layerClass)->void:
	var dot:Vector2 = dotOf(Rlayer)
	var ally:int = 0
	var enemy:int = 0
	var aimed:bool = false
	for i in Rlayer.covers:
		if i.slot == null:
			continue
		if i.slot.faction.factionName == "Regular":
			ally += 1
		else:
			enemy += 1
			aimed = aimed or i.slot.plan == vojnikClass.plans.AIM
	if Rlayer == assembly.layerCursor:
		draw_arc(dot, DOTSIZE + 5, 0, TAU, 24, Color.WHITE, 2)
		var front:Vector3 = -assembly.camera.originalBasis.z
		draw_line(dot, dot + Vector2(front.x, front.z).normalized() * (DOTSIZE + 14), Color.WHITE, 2)
	draw_circle(dot, DOTSIZE, AIMCOLOR if aimed else DOTCOLOR)
	var font:Font = ThemeDB.fallback_font
	if ally > 0:
		draw_string(font, dot + Vector2(-26, 5), str(ally), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ALLYCOLOR)
	if enemy > 0:
		draw_string(font, dot + Vector2(17, 5), str(enemy), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, ENEMYCOLOR)

func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var layer:layerClass = layerAt(event.position)
		if layer != null:
			assembly.setCursor(layer)
		accept_event()

func layerAt(Rpos:Vector2)->layerClass:
	var nearest:layerClass = null
	for i in layers:
		var far:float = dotOf(i).distance_to(Rpos)
		if far <= CLICKSIZE and (nearest == null or far < dotOf(nearest).distance_to(Rpos)):
			nearest = i
	return nearest
```
