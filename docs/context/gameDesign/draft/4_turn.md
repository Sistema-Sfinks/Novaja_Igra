# 4. 턴, 적 예고, 적 행동

## 원리
내 턴 → 적 턴(예고해 둔 일을 한 명씩) → 정리 → **다음 예고를 정하고 자세로 보여 줌** → 내 턴. 적은 이미 정한 일을 하므로, 플레이어는 자세를 보고 쏠지 피할지 고른다.

## 왜 이렇게
- **예고 = `plan` 하나**: 자세는 `setPlan`이 바꾸고 행동은 `runPlan`이 한다. 나중에 행동을 늘리려면 이름 하나와 두 함수의 한 줄씩만 더하면 된다.
- **지휘관과 개인을 나눔**: 몇 명이 겨눌지는 `factionClass`의 표(`shootLimits`), 무엇을 할지는 병력이 정한다. 난이도는 표만 고치면 된다.
- **맞으면 예고가 사라짐**: 내가 먼저 쏘는 이점이 여기서 나온다.
- **누구를 쏠지는 쏘는 순간에 뽑음**: 무게는 1 + 2(가장 가까움) + 1(이번 턴에 사격). 같은 거리의 둘 중 쏜 쪽이 57%로 나오는 것을 확인했다.
- **맞을 확률은 `getHitChance` 하나**: 지금은 옮겼으면 30%, 아니면 70%. 6단계에서 이 함수 안만 바뀐다.
- **적 턴에는 아군 방향을 안 바꿈**: 맞을 때마다 돌아보면 옆을 맞을 일이 없어진다.

## 자세
| 예고 | 모습 |
|---|---|
| 겨눔 | 사격 그림에서 멈춤 |
| 도주 | 등을 돌림 |
| 다가옴 | 몸을 8도 기울임 |
| 제자리 | 대기 그림 |

## 쓰이는 곳
"행동 종료" 버튼은 이미 `manager.rollTurn()`을 부르고 있어 버튼은 안 고친다. `turnCount`는 5단계의 등장과 승패가 읽는다.

## 인스펙터에서 할 일
`corridor`의 `enemyExit`에 뒷문 레이어를 넣고, 도주조 병력의 `role`을 `RUNNER`로 바꾼다. 뒷문이 비어 있으면 아무도 안 도망친다.

## 정한 것 (12/23)
- **4-1. 자동 방향:** 가) 지금 넣음 (**결정**) / 나) 고정. 도주 자세가 "적 반대쪽 보기"라서 방향 계산이 필요하다. 병력의 `cover`는 앉기 전부터 지정돼 있으므로, 걱정했던 "모두 앉힌 뒤 한 번 더"는 필요 없었다.
- **뒷문:** 테스트 스테이지(`testBattle`)는 `layer4`.

## 코드
> 통째로 바꿀 때는 `code/4_turn/`에 이 단계까지 끝난 파일이 있습니다. 60cdddc 뒤로 그 파일을 고치셨으면 아래처럼 함수별로 붙이세요. 새 함수는 옛 코드를 묶은 `"""`보다 **위에** 넣어야 켜집니다.

### [battleManager.gd](code/4_turn/battle/battleScenes/battleManager/battleManager.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
enum phases {PLAYER, ENEMY}
var phase:phases = phases.PLAYER
var turnCount:int = 1
```

**통째로 바꿀 함수:** `begin`, `onVojnikClicked`, `onCoverClicked`, `select`
```gdscript
func begin(Rpack:battleClass)->void: ##battle.gd의 loadBattle이 부름
	pack = Rpack
	playerFaction = pack.factions[pack.playerFactionKey]
	phase = phases.PLAYER
	turnCount = 1
	for i in getEnemyFactions():
		i.planTurn(turnCount)

func onVojnikClicked(Rvojnik:vojnikClass)->void:
	if isLocked():
		return
	if Rvojnik.faction == playerFaction:
		select(Rvojnik)
	elif selected != null and not selected.acted:
		if selected.canShoot(Rvojnik):
			orderShoot(selected, Rvojnik)
		else:
			Rvojnik.popText("못 쏨")

func onCoverClicked(Rcover:coverClass)->void:
	if isLocked() or selected == null or selected.acted:
		return
	if selected.canMoveTo(Rcover):
		orderMove(selected, Rcover)

func select(Rvojnik:vojnikClass)->void:
	if isLocked():
		return
	selected = Rvojnik
	refreshTints()
```

**새 함수:** `getEnemyFactions`, `isLocked`, `rollTurn`, `finishTurn`. 순서는 상관없습니다
```gdscript
func getEnemyFactions()->Array[factionClass]:
	var enemies:Array[factionClass] = []
	for i in pack.factions.values():
		if i != playerFaction:
			enemies.append(i)
	return enemies

func isLocked()->bool: ##지금 클릭을 받으면 안 되나
	return busy or phase != phases.PLAYER or pack == null

func rollTurn()->void: ##"행동 종료" 버튼이 부름
	if isLocked():
		return
	select(null)
	phase = phases.ENEMY
	for i in playerFaction.vojniks: ##적이 움직였을 수 있으니 방향을 다시 잡고, 적 턴에는 안 바꿈
		i.adjustDirection()
	for i in getEnemyFactions():
		await i.runTurn()
		if pack == null: ##적 턴 도중에 전투가 끝남
			return
	finishTurn()

func finishTurn()->void:
	turnCount += 1
	for i in pack.factions.values():
		i.startTurn()
	for i in getEnemyFactions():
		i.planTurn(turnCount)
	phase = phases.PLAYER
	refreshTints()
```

### [corridorClass.gd](code/4_turn/battle/battleScenes/corridorClass/corridorClass.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
@export var enemyExit:layerClass ##적이 도망치는 뒷문. 비우면 아무도 안 도망침
```

### [factionClass.gd](code/4_turn/battle/battleScenes/factionClass/factionClass.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
@export var shootLimits:Array[int] = [1, 2, 2, 3, 3, 3] ##턴마다 최대 몇 명이 겨누나. 넘으면 마지막 값
var escapedCount:int = 0
```

**새 함수:** `startTurn`, `planTurn`, `runTurn`. 순서는 상관없습니다
```gdscript
func startTurn()->void:
	for i in vojniks:
		i.startTurn()

func planTurn(Rturn:int)->void: ##지휘관. 몇 명이 겨눌지는 표가, 누가 겨눌지는 거리가 정함
	var limit:int = shootLimits[mini(Rturn, shootLimits.size()) - 1]
	var shooters:Array[vojnikClass] = []
	for i in vojniks:
		if i.role == vojnikClass.roles.RUNNER and i.getLayer().get_parent().enemyExit != null:
			i.setPlan(vojnikClass.plans.ESCAPE)
		elif not i.getTargets().is_empty():
			shooters.append(i)
		elif i.getNearestFoe() != null:
			i.setPlan(vojnikClass.plans.ADVANCE)
	shooters.sort_custom(func(a, b): return a.distanceTo(a.getNearestFoe()) < b.distanceTo(b.getNearestFoe()))
	for i in shooters.size():
		shooters[i].setPlan(vojnikClass.plans.AIM if i < limit else vojnikClass.plans.HOLD)

func runTurn()->void:
	for i in vojniks.duplicate(): ##도는 중에 도주한 병력이 빠지므로 복사본으로
		if is_instance_valid(i):
			await i.runPlan()
```

### [layerClass.gd](code/4_turn/battle/battleScenes/layerClass/layerClass.gd)
**새 함수:** `getEmptyCover`. 순서는 상관없습니다
```gdscript
func getEmptyCover()->coverClass:
	for i in covers:
		if i.slot == null:
			return i
	return null
```

### [vojnikClass.gd](code/4_turn/battle/battleScenes/vojnikClass/vojnikClass.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
enum roles {SHOOTER, RUNNER} ##사격조, 도주조
enum plans {HOLD, AIM, ADVANCE, ESCAPE} ##제자리, 겨눔, 다가옴, 도주
@export var role:roles = roles.SHOOTER
var plan:plans = plans.HOLD ##다음 적 턴에 할 일. 자세로 보여 줌
var lookingBack:bool = false ##레이어 앞쪽(-z)의 반대를 보나
```

**통째로 바꿀 함수:** `adjustDirection`, `settle`, `takeHit`
```gdscript
func adjustDirection()->void: ##가장 가까운 적 쪽으로. 못 정하면 보던 쪽 그대로
	var foe:vojnikClass = getNearestFoe()
	if foe != null:
		var step:layerClass = getLayer().firstSteps.get(foe.getLayer(), getLayer())
		var toFoe:Vector3 = getLayer().position.direction_to(step.position)
		var side:float = toFoe.dot(-getLayer().basis.z)
		if absf(side) > 0.1:
			lookingBack = side < 0
	place(lookingBack)

func settle(Rcv:coverClass)->bool:
	if Rcv.slot != null:
		assert(false,"같은 초기 지점에 할당된 vojnik 존재")
		return false
	if cover == null: assert(false,"초기 지점 지정 안된 vojnik 존재")
	if cover.slot == self: ##내가 앉은 자리일 때만 비움
		cover.slot = null
	Rcv.slot = self
	cover = Rcv
	adjustDirection()
	return true

func takeHit(Ramt:int)->void:
	hp -= Ramt
	popText("-" + str(Ramt))
	if hp <= 0:
		leave()
	elif plan != plans.HOLD: ##맞은 적은 이번 행동을 잃음
		setPlan(plans.HOLD)
```

**새 함수:** `distanceTo`, `getFoes`, `getNearestFoe`, `place`, `setPlan`, `runPlan`, `fire`, `getTargets`, `pickTarget`, `getHitChance`, `stepTo`, `runAway`, `startTurn`. 순서는 상관없습니다
```gdscript
func distanceTo(Rvojnik:vojnikClass)->int:
	return getLayer().distances.get(Rvojnik.getLayer(), 99)

func getFoes()->Array[vojnikClass]:
	var foes:Array[vojnikClass] = []
	for i in faction.hostile:
		foes.append_array(i.vojniks)
	return foes

func getNearestFoe()->vojnikClass:
	var nearest:vojnikClass = null
	for i in getFoes():
		if nearest == null or distanceTo(i) < distanceTo(nearest):
			nearest = i
	return nearest

func place(Rback:bool)->void: ##엄폐물 뒤에 세움. 뒤는 바라보는 쪽의 반대
	basis = cover.global_basis
	if Rback:
		basis.z *= -1
		basis.x *= -1
	position = cover.global_position + basis*Vector3(0,0,0.3)

func setPlan(Rplan:plans)->void: ##예고. 동작 직전에 멈춘 자세로 보여 줌
	plan = Rplan
	adjustDirection()
	visual.rotation_degrees.z = 0
	showShot(plan == plans.AIM)
	if plan == plans.ADVANCE:
		visual.rotation_degrees.z = 8
	elif plan == plans.ESCAPE:
		place(not lookingBack)

func runPlan()->void:
	var now:plans = plan
	setPlan(plans.HOLD)
	match now:
		plans.AIM:
			await fire()
		plans.ADVANCE:
			var foe:vojnikClass = getNearestFoe()
			if foe != null: ##같은 턴에 먼저 쏜 적이 마지막 아군을 쓰러뜨렸을 수 있음
				await stepTo(foe.getLayer())
		plans.ESCAPE:
			await runAway()

func fire()->void:
	var tgt:vojnikClass = pickTarget()
	if tgt == null:
		popText("놓침")
		return
	await shoot(tgt, Global.Random.randf() < tgt.getHitChance(self))

func getTargets()->Array[vojnikClass]:
	var targets:Array[vojnikClass] = []
	for i in getFoes():
		if canShoot(i):
			targets.append(i)
	return targets

func pickTarget()->vojnikClass: ##무게 = 1 + 2(가장 가까움) + 1(이번 턴에 사격함)
	var targets:Array[vojnikClass] = getTargets()
	if targets.is_empty():
		return null
	var nearest:int = 99
	for i in targets:
		nearest = mini(nearest, distanceTo(i))
	var weights:PackedFloat32Array = []
	for i in targets:
		weights.append(1.0 + (2.0 if distanceTo(i) == nearest else 0.0) + (1.0 if i.shotThisTurn else 0.0))
	return targets[Global.Random.rand_weighted(weights)]

func getHitChance(Rattacker:vojnikClass)->float: ##내가 맞을 확률. 엄폐도를 넣을 때 여기만 바꿈
	return 0.3 if movedThisTurn else 0.7

func stepTo(Rlayer:layerClass)->void:
	var next:layerClass = getLayer().firstSteps.get(Rlayer, getLayer())
	var empty:coverClass = next.getEmptyCover()
	if next != getLayer() and empty != null:
		await moveTo(empty)

func runAway()->void:
	var exit:layerClass = getLayer().get_parent().enemyExit
	if getLayer() == exit:
		faction.escapedCount += 1
		popText("도주")
		leave()
	else:
		await stepTo(exit)

func startTurn()->void:
	acted = false
	movedThisTurn = false
	shotThisTurn = false
```
