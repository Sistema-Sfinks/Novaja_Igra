# 4. 결과 창, 다시 하기, 다음 임무 열기
## 원리
`event_endBattle` 하나가 승패를 맡는다. 이기면 다음 임무를 열고 나간다(정하신 대로). 지면 전투를 멈추고 까닭과 함께 **다시 하기 / 나가기** 창을 띄운다.

## 왜 이렇게
- **진 까닭을 한 줄로**(`reason`): "놈들이 달아났다."처럼 왜 졌는지 모르면 다시 할 마음이 안 든다.
- **다시 하기는 스테이지 씬을 새로 불러옴**: 되돌릴 값을 하나씩 챙기지 않아도 된다. 그래서 스테이지는 `.tscn` 파일이어야 한다.
- **해금은 이미 있는 `Global.stg1~3`을 켬**: 캠페인 화면이 이미 그것을 읽는다.

## 쓰이는 곳
스테이지의 승리 트리거와 패배 트리거에 `event_endBattle`을 하나씩 건다. 지금 `testBattle`의 승리 이벤트(`event_unloadBattle`)는 회색 화면이 남으니 이것으로 바꾸면 된다.

## 정할 것
- **4-1. 졌을 때:** 가) 다시 하기 / 나가기 창 (추천) / 나) 바로 나감
- **4-2. 해금 기록:** 가) 지금처럼 게임을 끄면 사라짐 (추천. 부스에서 다음 사람이 처음부터 한다) / 나) 파일로 저장
- 창과 단추는 아직 고도 기본 모양이다.

## 코드
> `patches/4_result.patch`에 이 단계에서 바뀌는 것이 그림까지 모두 들어 있다. `code/4_result/`에는 이 단계까지 끝난 스크립트가 있다. 새 함수는 옛 코드를 묶은 `"""`보다 **위에** 넣어야 켜진다.

### [battle.gd](code/4_result/battle/battle.gd)
**새 함수:** `showResult`, `retry`. 순서는 상관없습니다
```gdscript
func showResult(Rwon:bool, Rtitle:String, Rreason:String)->void: ##전투를 멈추고 결과 창을 띄움
	eventManager.turnOff()
	manager.busy = true ##남은 클릭을 막음
	var lines:Array[String] = []
	if Rreason != "":
		lines.append(Rreason)
	var escaped:int = 0
	for i in manager.getEnemyFactions():
		escaped += i.escapedCount
	lines.append("버틴 차례 " + str(manager.turnCount - 1) + "   놓친 놈 " + str(escaped))
	var keys:Dictionary[String, Callable] = {}
	if not Rwon:
		keys["다시 하기"] = retry
	keys["나가기"] = exitBattle
	var title:String = Rtitle
	if title == "":
		title = "임무 완료" if Rwon else "임무 실패"
	var window:resultClass = resultClass.new()
	interface.add_child(window)
	window.open(title, lines, keys)

func retry()->void: ##같은 스테이지를 처음부터
	var path:String = battlePack.scene_file_path
	exitBattle()
	Global.startBattle(load(path).instantiate())
```

### [resultClass.gd](code/4_result/battle/battleScenes/battleInterface/resultClass.gd)
**새 파일** (44줄). 위치는 `battle/battleScenes/battleInterface/resultClass.gd`
```gdscript
extends Control
class_name resultClass ##전투가 끝난 뒤의 창. 제목, 몇 줄, 단추

const DARK:Color = Color(0, 0, 0, 0.72)
const INK:Color = Color(0.93, 0.95, 0.91)

func open(Rtitle:String, Rlines:Array[String], Rkeys:Dictionary[String, Callable])->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP ##뒤의 전장이 눌리지 않게
	var back:ColorRect = ColorRect.new()
	back.color = DARK
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	var box:VBoxContainer = VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 12)
	add_child(box)
	addText(box, Rtitle, 52)
	for i in Rlines:
		addText(box, i, 24)
	var row:HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	for i in Rkeys:
		var key:Button = Button.new()
		key.text = i
		key.custom_minimum_size = Vector2(170, 48)
		key.add_theme_font_override("font", battleHudClass.HANGUL)
		key.add_theme_font_size_override("font_size", 24)
		key.pressed.connect(Rkeys[i], CONNECT_ONE_SHOT)
		row.add_child(key)

func addText(Rbox:VBoxContainer, Rtext:String, Rsize:int)->void:
	var label:Label = Label.new()
	label.text = Rtext
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", battleHudClass.HANGUL)
	label.add_theme_font_size_override("font_size", Rsize)
	label.add_theme_color_override("font_color", INK)
	Rbox.add_child(label)
```

### [event_endBattle.gd](code/4_result/events/battleEventClass/event_endBattle.gd)
**새 파일** (16줄). 위치는 `events/battleEventClass/event_endBattle.gd`
```gdscript
extends battleEventClass ##승패. 이기면 다음 임무를 열고 나감, 지면 다시 할지 물음

@export var won:bool = true
@export var stage:int = 1 ##이기면 열어 줄 임무 번호. 1이면 임무 1을 깬 것
@export var showWhenWon:bool = false ##이겼을 때도 창을 보여 주나
@export var title:String = "" ##비우면 "임무 완료" / "임무 실패"
@export var reason:String = "" ##진 까닭 한 줄. "놈들이 달아났다."

func action()->void:
	var battle:Node = get_tree().current_scene
	if won:
		Global.clearStage(stage)
		if not showWhenWon:
			battle.exitBattle()
			return
	battle.showResult(won, title, reason)
```

### [Global.gd](code/4_result/global/Global.gd)
**새 함수:** `clearStage`. 순서는 상관없습니다
```gdscript
func clearStage(Rnumber:int)->void: ##임무를 깼다고 적음. 캠페인 화면이 이걸 보고 다음 임무를 엶
	set("stg" + str(Rnumber), true)
```
