# 3. 무전, 목표, 튜토리얼 오버레이
## 원리
- **가운데 판 한 줄**: 평소에는 지금 목표, 무전이 오면 몇 초 동안 무전이 보이고 다시 목표로 돌아간다.
- **튜토리얼**: 화면을 어둡게 덮고 누를 곳만 밝게 남긴다. 그 행동을 하면 다음으로 넘어간다.

## 왜 이렇게
- **단계 하나 = 노드 하나**(`tutorialStepClass`): 글, 밝힐 곳, 넘어가는 조건, 다음 단계를 인스펙터에서 고른다. 코드를 안 고치고 문장을 바꿀 수 있다.
- **밝은 곳 밖은 눌리지 않음**: 부스에서 처음 하는 사람이 다른 것을 눌러 순서가 꼬이는 것을 막는다.
- **가리킬 것이 화면 밖이면 카메라가 먼저 그 자리로 간다.**

| 밝힐 곳 `spot` | 넘어가는 조건 `goal` |
|---|---|
| 병력, 엄폐물, 엄폐도 칸, 배치도의 점, 행동 종료, 카메라 단추, 숫자판 | 아무 데나 누름, 병력 고름, 쏨, 옮김, 차례 넘김, 다른 곳을 봄 |

## 쓰이는 곳
| 이벤트 | 하는 일 |
|---|---|
| `event_radio` | 무전 한 줄 |
| `event_setGoal` | 목표 한 줄 |
| `event_showTutorial` | 첫 단계를 띄움 |

임무 1은 `trigger_battleStarted`, `trigger_turnPassed`(턴 2, 3), 새로 만든 `trigger_coverLow`(엄폐도 두 칸 이하)에 하나씩 걸면 [tutorial.md](../tutorial.md)의 순서가 된다. **문장은 아직 스테이지에 안 넣었다.**

> 주의: 트리거는 발동하면 밑의 이벤트 노드까지 지운다. 튜토리얼 단계는 지워지기 전에 옮겨 두게 했으니 어디에 놓아도 된다.

## 정할 것
- **3-1. 튜토리얼 중 다른 곳을 누르면:** 가) 안 눌림 (추천) / 나) 눌리고 튜토리얼이 닫힘

## 코드
> `patches/3_tutorial.patch`에 이 단계에서 바뀌는 것이 그림까지 모두 들어 있다. `code/3_tutorial/`에는 이 단계까지 끝난 스크립트가 있다. 새 함수는 옛 코드를 묶은 `"""`보다 **위에** 넣어야 켜진다.

### [battleHudClass.gd](code/3_tutorial/battle/battleScenes/battleInterface/battleHudClass.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
var goal:String = "" ##말이 없을 때 대신 보이는 지금 목표
var messageLeft:float = 0 ##0보다 크면 이만큼 뒤에 message를 지움
var tutorial:tutorialClass
var assembly:subViewportAssembly
```

**통째로 바꿀 함수:** `setup`, `_process`, `drawLights`
```gdscript
func setup(Rinterface:battleInterface, Rmanager:battleManager)->void:
	manager = Rmanager
	assembly = Rinterface.viewportAssembly
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	digits = getPiece("digits")
	addPanel(BAR, "bar")
	addPanel(MAP, MAPGLASS)
	lights = Control.new()
	lights.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lights.material = CanvasItemMaterial.new()
	lights.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	lights.draw.connect(drawLights)
	add_child(lights)
	minimapSpot = Control.new()
	minimapSpot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(minimapSpot)
	fitTo(minimapSpot, GRAPH)
	addKey(ENDKEY, "endKey", Rinterface._on_roll_turn_button_button_down)
	addKey(CAMERAKEY, "cameraKey", Rinterface.viewportAssembly.camera.flip)
	addKey(PAUSEKEY, "pauseKey", Rinterface._on_exit_pressed)
	tutorial = tutorialClass.new()
	add_child(tutorial) ##맨 위에
	tutorial.setup(self)

func _process(delta:float)->void:
	if messageLeft > 0:
		messageLeft -= delta
		if messageLeft <= 0:
			message = ""
	lights.queue_redraw()

func drawLights()->void:
	if manager == null or manager.pack == null:
		return
	var enemies:int = 0
	for i in manager.getEnemyFactions():
		enemies += i.vojniks.size()
	var counts:Array[int] = [manager.turnCount, manager.playerFaction.vojniks.size(), enemies]
	for i in counts.size():
		var text:String = str(mini(counts[i], 99)).lpad(2)
		for j in 2:
			if text[j] == " ": ##앞자리가 비면 꺼진 채로
				continue
			var center:Vector2 = Vector2(DIGITCENTERS[i] + DIGITGAP * (j - 0.5), DIGITY)
			var sheetSize:Vector2 = Vector2(digits.get_width() / 10.0, digits.get_height())
			lights.draw_texture_rect_region(digits, Rect2(center - DIGITSIZE / 2, DIGITSIZE), Rect2(Vector2(sheetSize.x * int(text[j]), 0), sheetSize))
	var line:String = message if message != "" else goal
	lights.draw_string(HANGUL, Vector2(474, 558), line, HORIZONTAL_ALIGNMENT_LEFT, 360, 18, PRINT if message != "" else PRINT.darkened(0.25))
```

**새 함수:** `say`. 순서는 상관없습니다
```gdscript
func say(Rtext:String, Rseconds:float)->void:
	message = Rtext
	messageLeft = Rseconds
```

### [tutorialClass.gd](code/3_tutorial/battle/battleScenes/tutorial/tutorialClass.gd)
**새 파일** (114줄). 위치는 `battle/battleScenes/tutorial/tutorialClass.gd`
길어서 위 링크로 본다.

### [tutorialStepClass.gd](code/3_tutorial/battle/battleScenes/tutorial/tutorialStepClass.gd)
**새 파일** (11줄). 위치는 `battle/battleScenes/tutorial/tutorialStepClass.gd`
```gdscript
extends Node
class_name tutorialStepClass ##튜토리얼 한 단계. 스테이지에 노드로 두고 인스펙터에서 채움

enum spots {NONE, VOJNIK, COVER, LAYERONMAP, GAUGE, ENDKEY, CAMERAKEY, COUNTS} ##밝게 남길 곳
enum goals {CLICK, SELECT, SHOOT, MOVE, ENDTURN, LOOK} ##무엇을 하면 넘어가나

@export_multiline var text:String = ""
@export var spot:spots = spots.NONE
@export var target:Node3D ##VOJNIK과 GAUGE는 병력, COVER는 엄폐물, LAYERONMAP은 레이어
@export var goal:goals = goals.CLICK
@export var next:tutorialStepClass ##이어서 나올 단계. 비우면 끝
```

### [event_radio.gd](code/3_tutorial/events/battleEventClass/event_radio.gd)
**새 파일** (7줄). 위치는 `events/battleEventClass/event_radio.gd`
```gdscript
extends battleEventClass ##가운데 판에 한 줄. 무전이나 외침

@export var text:String = ""
@export var seconds:float = 5 ##0이면 다음 말이 올 때까지

func action()->void:
	get_tree().current_scene.interface.hud.say(text, seconds)
```

### [event_setGoal.gd](code/3_tutorial/events/battleEventClass/event_setGoal.gd)
**새 파일** (6줄). 위치는 `events/battleEventClass/event_setGoal.gd`
```gdscript
extends battleEventClass ##지금 목표. 말이 없을 때 가운데 판에 남아 있음

@export var text:String = ""

func action()->void:
	get_tree().current_scene.interface.hud.goal = text
```

### [event_showTutorial.gd](code/3_tutorial/events/battleEventClass/event_showTutorial.gd)
**새 파일** (11줄). 위치는 `events/battleEventClass/event_showTutorial.gd`
```gdscript
extends battleEventClass

@export var step:tutorialStepClass ##첫 단계. 다음은 step.next가 이어 줌

func action()->void:
	var tutorial:tutorialClass = get_tree().current_scene.interface.hud.tutorial
	var i:tutorialStepClass = step
	while i != null and i.get_parent() != tutorial: ##트리거가 발동하면 밑의 노드까지 지워지므로 옮겨 둠
		i.reparent(tutorial)
		i = i.next
	tutorial.begin(step)
```

### [trigger_coverLow.gd](code/3_tutorial/events/battleTriggerClass/trigger_coverLow.gd)
**새 파일** (6줄). 위치는 `events/battleTriggerClass/trigger_coverLow.gd`
```gdscript
extends battleTriggerClass ##아군 누구든 엄폐도가 이만큼 이하로 떨어지면 발동. "자리를 옮겨라" 안내에 씀

@export var cells:int = 2

func check()->bool:
	return get_tree().current_scene.manager.playerFaction.vojniks.any(func(i): return i.coverGauge <= cells)
```
