# 7. 활주로 추격
## 원리
비행기까지 18칸. 차례마다 최대 9, 7, 5, 3, 1칸을 좁힌다. 비행기가 빨라져서 줄어든다. 다섯 차례 안에 못 닿으면 진다.

| 행동 | 좁힘 | 위험 |
|---|---|---|
| 직진 | 전부 | 겨눈 차선이면 75%로 맞고 4칸 덜 좁힘 |
| 왼쪽, 오른쪽 | 2칸 덜 | 안 맞음 |
| 엄호 (두 번) | 전부 | 안 맞음 |

## 왜 이렇게
- **전투 화면 위에 덮는 화면**: 닿으면 걷히고 밑에서 기다리던 기내 전투가 바로 시작된다. 페이지를 오가지 않아 연결할 것이 없다.
- **겨눈 차선은 글자가 아니라 바닥의 먼지와 총구 방향으로** 보인다.
- **거리는 숫자가 아니라 비행기 크기로** 보인다. 오른쪽 위 막대는 차례마다 좁힐 수 있는 최대치다.

## 쓰이는 곳
임무 3의 `trigger_battleStarted`에 `event_startChase`를 건다. `whenLost`에는 `event_endBattle`(진 것), `whenCaught`에는 무전을 넣는다.

## 정할 것
- **7-1. 거리:** 가) 18 (추천) / 나) 20

| 하는 방식 | 18칸 | 20칸 |
|---|---|---|
| 아무거나 누름 | 70% | 44% |
| 겨누면 피하기만 | 80% | 39% |
| 직진만 | 31% | 31% |
| 겨누면 엄호, 다 쓰면 피하기 | 100% | 100% |

- 비행기와 차는 **임시 도형**이다. `planePicture`, `jeepPicture`, `roadPicture`에 그림을 넣으면 바뀐다. 에셋 계획에 이 그림이 아직 없다.

## 코드
> `patches/7_chase.patch`에 이 단계에서 바뀌는 것이 그림까지 모두 들어 있다. `code/7_chase/`에는 이 단계까지 끝난 스크립트가 있다. 새 함수는 옛 코드를 묶은 `"""`보다 **위에** 넣어야 켜진다.

**같이 들어가는 파일:** `chaseCover.png`, `chaseCoverDown.png`, `chaseGo.png`, `chaseGoDown.png`, `chaseLeft.png`, `chaseLeftDown.png`, `chaseRight.png`, `chaseRightDown.png` (`battle/battleScenes/battleInterface/hud/`)

### [battleHudClass.gd](code/7_chase/battle/battleScenes/battleInterface/battleHudClass.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
var pauseKey:TextureButton
```

**통째로 바꿀 함수:** `setup`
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
	supportKey = addKey(SUPPORTKEY, "supportKey", callSupport)
	pauseKey = addKey(PAUSEKEY, "pauseKey", Rinterface._on_exit_pressed)
	tutorial = tutorialClass.new()
	add_child(tutorial) ##맨 위에
	tutorial.setup(self)
```

**새 함수:** `cover`. 순서는 상관없습니다
```gdscript
func cover(Rscreen:Control)->void: ##조작판 위를 덮는 화면. Pause와 튜토리얼은 그 위에 남음
	add_child(Rscreen)
	move_child(Rscreen, pauseKey.get_index())
```

### [chaseClass.gd](code/7_chase/battle/battleScenes/chase/chaseClass.gd)
**새 파일** (265줄). 위치는 `battle/battleScenes/chase/chaseClass.gd`
길어서 위 링크로 본다.

### [event_startChase.gd](code/7_chase/events/battleEventClass/event_startChase.gd)
**새 파일** (34줄). 위치는 `events/battleEventClass/event_startChase.gd`
```gdscript
extends battleEventClass ##전투 화면을 덮고 추격을 시작. 놓치면 whenLost를 실행

@export var distance:float = 18 ##20이면 겨눔을 읽어야 이김
@export var covers:int = 2 ##엄호 사격 횟수
@export var planePicture:Texture2D
@export var jeepPicture:Texture2D
@export var roadPicture:Texture2D
@export var whenCaught:battleEventClass ##닿았을 때. 무전, 튜토리얼 등. 비워도 됨
@export var whenLost:battleEventClass ##놓쳤을 때. event_endBattle(won 끔)

func action()->void:
	var battle:Node = get_tree().current_scene
	var chase:chaseClass = chaseClass.new()
	chase.planePicture = planePicture
	chase.jeepPicture = jeepPicture
	chase.roadPicture = roadPicture
	battle.interface.hud.cover(chase)
	chase.setup(battle.interface.hud, distance, covers)
	battle.manager.busy = true ##밑의 전투는 멈춰 둠
	chase.S_finished.connect(finish.bind(battle))
	for i in [whenCaught, whenLost, self]: ##트리거가 발동하면 밑의 이벤트까지 지워지므로 추격 화면 밑으로 옮겨 둠
		if i != null:
			i.reparent(chase)

func delete()->void: ##추격이 끝나 화면이 사라질 때 같이 지워짐
	pass

func finish(Rcaught:bool, Rbattle:Node)->void:
	if Rcaught:
		Rbattle.manager.busy = false
		if whenCaught != null:
			whenCaught.action()
	elif whenLost != null:
		whenLost.action()
```
