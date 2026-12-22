# 5. 등장과 승패

## 원리
나중에 나올 적도 처음부터 스테이지에 놓아둔다. 등장 턴이 2 이상이면 `waiting` 목록에 넣고 숨겼다가, 그 턴이 되면 지정한 엄폐물에 앉힌다. 자리가 차 있으면 같은 레이어의 다른 엄폐물, 그것도 없으면 다음 턴에 다시 해 본다.

## 왜 이렇게
- **표 파일 대신 병력마다 숫자 하나**: 스테이지를 만들 때 병력을 놓고 `spawnTurn`, `role`, `cover`만 고르면 된다. 내일 스테이지를 만들 때 따로 볼 표가 없다.
- **`checkEmpty`가 `waiting`도 봄**: 첫 적 둘을 쓰러뜨렸을 때 바로 이겨 버리는 것을 막는다.
- **승패는 트리거로**: 이미 있는 "트리거 → 이벤트" 구조에 조건 두 개만 더했다.

| 트리거 | 조건 | 임무 1 |
|---|---|---|
| `trigger_turnPassed` | `turns` 턴을 버팀 | 6, 승리 |
| `trigger_escaped` | `limit`명을 놓침 | 2, 패배 |
| `trigger_friendlyEliminated` (있던 것) | 아군 전멸 | 패배 |

## 쓰이는 곳
세 임무 모두. 임무마다 숫자와 배치만 바꾼다. 버튼에는 "행동 종료 (3턴)"처럼 지금 턴이 나온다.

## 인스펙터에서 할 일
- 스테이지에 트리거 노드를 두고 이벤트를 잇는다. **패배 트리거를 승리보다 위에** 둔다. 같은 순간에 둘 다 맞으면 위의 것이 먼저 일어난다.
- 지금 스테이지 1의 전멸 승리는 `unloadBattle`과 클리어 표시뿐이라 전투 화면에 남는다. `event_exitBattle`로 바꿔야 나간다.
- 적이 나오는 레이어에는 엄폐물을 3개 이상 둔다.

## 정할 것
- **5-1. 등장을 어떻게 적나:** 가) 병력마다 숫자 (초안) / 나) 따로 표 파일
- **5-2. 이기면:** 가) 전투를 나감 (초안) / 나) 결과 창을 먼저. 나)는 `testEndWindow`를 띄우는 이벤트가 하나 더 필요하다.

## 코드
> 통째로 바꿀 때는 `code/5_spawnResult/`에 이 단계까지 끝난 파일이 있습니다. 60cdddc 뒤로 그 파일을 고치셨으면 아래처럼 함수별로 붙이세요. 새 함수는 옛 코드를 묶은 `"""`보다 **위에** 넣어야 켜집니다.

### [battle.gd](code/5_spawnResult/battle/battle.gd)
**통째로 바꿀 함수:** `loadBattle`, `unloadBattle`, `exitBattle`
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
	manager.S_turnStarted.disconnect(interface.showTurn)
	interface.viewportAssembly.S_vojnikClicked.disconnect(manager.onVojnikClicked)
	interface.viewportAssembly.S_coverClicked.disconnect(manager.onCoverClicked)
	interface.viewportAssembly.S_nothingClicked.disconnect(manager.select.bind(null))
	battlePack.queue_free.call_deferred()
	battlePack = null

func exitBattle()->void:
	eventManager.turnOff()
	Global.popPageFromStack()
	queue_free.call_deferred()
```

### [battleInterface.gd](code/5_spawnResult/battle/battleScenes/battleInterface/battleInterface.gd)
**새 함수:** `showTurn`. 순서는 상관없습니다
```gdscript
func showTurn(Rturn:int)->void:
	$level1/controlPanel/VBox/controlInterfaceBoard/rollTurnButton.text = "행동 종료 (" + str(Rturn) + "턴)"
```

### [battleManager.gd](code/5_spawnResult/battle/battleScenes/battleManager/battleManager.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
signal S_turnStarted(Rturn:int)
```

**통째로 바꿀 함수:** `finishTurn`
```gdscript
func finishTurn()->void:
	turnCount += 1
	for i in pack.factions.values():
		i.startTurn()
		i.spawnFor(turnCount)
	for i in getEnemyFactions():
		i.planTurn(turnCount)
	phase = phases.PLAYER
	refreshTints()
	S_turnStarted.emit(turnCount)
```

### [factionClass.gd](code/5_spawnResult/battle/battleScenes/factionClass/factionClass.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
var waiting:Array[vojnikClass] ##아직 등장 안 한 병력
```

**통째로 바꿀 함수:** `_ready`, `checkEmpty`
```gdscript
func _ready()->void:
	var childs:Array[Node] = get_children()
	for i in childs:
		if i is vojnikClass:
			if i.spawnTurn > 1:
				waiting.append(i)
				i.hideAway()
			else:
				vojniks.append(i)

func checkEmpty()->bool:
	return vojniks.is_empty() and waiting.is_empty() ##올 병력이 남았으면 전멸이 아님
```

**새 함수:** `spawnFor`. 순서는 상관없습니다
```gdscript
func spawnFor(Rturn:int)->void:
	for i in waiting.duplicate():
		if i.spawnTurn > Rturn:
			continue
		var spot:coverClass = i.cover if i.cover.slot == null else i.getLayer().getEmptyCover()
		if spot == null: ##자리가 없으면 다음 턴에 다시
			continue
		waiting.erase(i)
		vojniks.append(i)
		i.visible = true
		i.settle(spot)
```

### [vojnikClass.gd](code/5_spawnResult/battle/battleScenes/vojnikClass/vojnikClass.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
@export var spawnTurn:int = 1 ##몇 턴에 나타나나. 1이면 처음부터
```

**새 함수:** `hideAway`. 순서는 상관없습니다
```gdscript
func hideAway()->void: ##등장 전. 안 보이고 안 눌리는 먼 곳에 둠
	visible = false
	position = Vector3(0, -1000, 0)
```

### [battleEventManagerClass.gd](code/5_spawnResult/events/battleEventManagerClass/battleEventManagerClass.gd)
**통째로 바꿀 함수:** `_process`
```gdscript
func _process(delta):
	if run:
		for i in triggers:
			if i.do():
				triggers.erase(i)
			if run == false: ##전투가 끝났으면 나머지는 안 봄
				return
```

### [trigger_escaped.gd](code/5_spawnResult/events/battleTriggerClass/trigger_escaped.gd)
**새 파일.** 위치는 `events/battleTriggerClass/trigger_escaped.gd`
```gdscript
extends battleTriggerClass
@export var limit:int = 2 ##이만큼 놓치면 발동

func check()->bool:
	var escaped:int = 0
	for i in get_tree().current_scene.manager.getEnemyFactions():
		escaped += i.escapedCount
	return escaped >= limit
```

### [trigger_turnPassed.gd](code/5_spawnResult/events/battleTriggerClass/trigger_turnPassed.gd)
**새 파일.** 위치는 `events/battleTriggerClass/trigger_turnPassed.gd`
```gdscript
extends battleTriggerClass
@export var turns:int = 6 ##이만큼 버티면 발동

func check()->bool:
	return get_tree().current_scene.manager.turnCount > turns
```
