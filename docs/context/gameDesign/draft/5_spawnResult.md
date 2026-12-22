# 5. 등장과 승패

## 원리
나중에 나올 적도 처음부터 스테이지에 놓아둔다. 등장 턴이 2 이상이면 `waiting` 목록에 넣고 숨겼다가, 그 턴이 되면 지정한 엄폐물에 앉힌다. 자리가 차 있으면 같은 레이어의 다른 엄폐물, 그것도 없으면 다음 턴에 다시 해 본다.

## 왜 이렇게
- **표 파일 대신 병력마다 숫자 하나**: 스테이지를 만들 때 병력을 놓고 `spawnTurn`, `role`, `cover`만 고르면 된다. 내일 스테이지를 만들 때 따로 볼 표가 없다.
- **`checkEmpty`가 `waiting`도 봄**: 첫 적 둘을 쓰러뜨렸을 때 바로 이겨 버리는 것을 막는다. 이벤트로만 나오는 병력(`spawnTurn` 0)은 세지 않는다. 세면 "전멸하면 2차 등장"이 영영 안 일어난다.
- **예고를 정하기 직전에 트리거를 한 번 더 검사**: 트리거는 매 프레임 검사라, 그냥 두면 적이 예고가 정해진 **뒤에** 나타나 그 턴에 아무것도 안 한다.
- **승패는 트리거로**: 이미 있는 "트리거 → 이벤트" 구조에 조건 두 개만 더했다.

| 트리거 | 조건 | 임무 1 |
|---|---|---|
| `trigger_turnPassed` | `turns` 턴을 버팀 | 6, 승리 |
| `trigger_escaped` | `limit`명을 놓침 | 2, 패배 |
| `trigger_friendlyEliminated` (있던 것) | 아군 전멸 | 패배 |

## 만들어 두신 battleEvent로 등장시키기
된다. 새 이벤트 `event_spawnVojnik` 하나만 더했고 트리거와 이벤트 구조는 그대로 쓴다.

| 언제 나오나 | 쓰는 것 |
|---|---|
| 정해진 턴에 그냥 나옴 | 병력의 `spawnTurn`에 턴 숫자. 노드를 안 만들어도 됨 |
| 조건이 있거나, 컷신·무전과 같이 나옴 | `spawnTurn` 0 + 트리거 → `event_spawnVojnik` |

- **3턴에 무전과 함께 증원:** `trigger_turnPassed`(`turns` 2) → `event_battleEventArray` → [`event_spawnVojnik`, `event_runCutScene`]
- **1차를 다 쓰러뜨리면 2차 등장:** `trigger_enemyEliminated` → `event_spawnVojnik`. 이 트리거를 승리 트리거보다 **위에** 둔다.
- `turns`는 "이만큼 지나면"이라 **나올 턴보다 1 작게** 적는다.
- 내 턴 도중에 나온 적은 그 턴에는 서 있기만 하고, 다음 턴부터 예고한다.

## 쓰이는 곳
세 임무 모두. 임무마다 숫자와 배치만 바꾼다. 버튼에는 "행동 종료 (3턴)"처럼 지금 턴이 나온다.

## 인스펙터에서 할 일
- 스테이지에 트리거 노드를 두고 이벤트를 잇는다. **패배 트리거를 승리보다 위에** 둔다. 같은 순간에 둘 다 맞으면 위의 것이 먼저 일어난다.
- 지금 스테이지 1의 전멸 승리는 `unloadBattle`과 클리어 표시뿐이라 전투 화면에 남는다. `event_exitBattle`로 바꿔야 나간다.
- 적이 나오는 레이어에는 엄폐물을 3개 이상 둔다.
- 이벤트로 나올 병력은 `spawnTurn`을 0으로, 이벤트의 `vojniks`에 그 병력을 넣는다.

## 정한 것 (12/23)
- **5-1. 등장을 어떻게 적나:** 가) 병력마다 숫자 (**결정**) / 나) 따로 표 파일
- **5-2. 이기면:** 가) 전투를 나감 (**결정**) / 나) 결과 창을 먼저. 나)는 `testEndWindow`를 띄우는 이벤트가 하나 더 필요하다.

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
	var events:battleEventManagerClass = get_parent().eventManager
	events.checkTriggers() ##이벤트로 나온 적도 예고에 끼도록 먼저 검사
	if events.run == false: ##여기서 이기거나 짐
		return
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
			if i.spawnTurn != 1:
				waiting.append(i)
				i.hideAway()
			else:
				vojniks.append(i)

func checkEmpty()->bool:
	return vojniks.is_empty() and waiting.all(func(i): return i.spawnTurn == 0) ##올 때가 정해진 병력이 남았으면 전멸이 아님
```

**새 함수:** `spawnFor`. 순서는 상관없습니다
```gdscript
func spawnFor(Rturn:int)->void:
	for i in waiting.duplicate():
		if i.spawnTurn == 0 or i.spawnTurn > Rturn:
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
@export var spawnTurn:int = 1 ##몇 턴에 나타나나. 1이면 처음부터, 0이면 event_spawnVojnik이 부를 때
```

**새 함수:** `hideAway`. 순서는 상관없습니다
```gdscript
func hideAway()->void: ##등장 전. 안 보이고 안 눌리는 먼 곳에 둠
	visible = false
	position = Vector3(0, -1000, 0)
```

### [event_spawnVojnik.gd](code/5_spawnResult/events/battleEventClass/event_spawnVojnik.gd)
**새 파일.** 위치는 `events/battleEventClass/event_spawnVojnik.gd`
```gdscript
extends battleEventClass

@export var vojniks:Array[vojnikClass] ##spawnTurn을 0으로 둔 병력들

func action()->void:
	var turn:int = get_tree().current_scene.manager.turnCount
	for i in vojniks:
		i.spawnTurn = turn ##이제 나와도 됨. 자리가 없으면 다음 턴에 다시 해 봄
		i.faction.spawnFor(turn)
```

### [battleEventManagerClass.gd](code/5_spawnResult/events/battleEventManagerClass/battleEventManagerClass.gd)
**통째로 바꿀 함수:** `_process`
```gdscript
func _process(delta):
	checkTriggers()
```

**새 함수:** `checkTriggers`. 순서는 상관없습니다
```gdscript
func checkTriggers()->void: ##매 프레임, 그리고 턴이 바뀔 때 battleManager가 한 번 더
	if run == false:
		return
	for i in triggers.duplicate(): ##도는 중에 빠지면 다음 것을 건너뛰므로 복사본으로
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
