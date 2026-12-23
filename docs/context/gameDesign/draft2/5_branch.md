# 5. 임무 2의 갈래, 자동소총
## 원리
| 기능 | 하는 일 |
|---|---|
| 갈래 카메라 | 휠로 90도 꺾인 갈래에 들어가도 **가던 쪽**을 본다 |
| `trigger_layerReached` | 정해 둔 레이어에 들어가면 발동. 증원, 무전, 컷신 |
| `GUNNER` | 고른 한 명에게 연달아 쏨 (결정. 초안은 레이어 전체였음) |
| 옆구리 | 아군이 엄폐가 안 되는 쪽에서 쏘면 피해 2 |

## 왜 이렇게
- **카메라**: 지금은 방향이 90도일 때 부호가 0 근처라 여덟 경우 중 넷에서 온 길을 되돌아본다. "보고 싶은 쪽"을 함께 넘기고, 확실히 반대일 때만 뒤집게 했다. 16가지를 모두 통과했다.
- **자동소총은 나온 턴에 안 쏨**: 이벤트로 나와 예고부터 한다. 피할 한 턴이 있다.
- **옆구리 피해 2는 아군만**: 나눠 보낸 보람을 만든다. 적까지 두 배면 아군이 너무 쉽게 죽는다.

## 쓰이는 곳
임무 2 스테이지. 자동소총 적은 `role`을 `GUNNER`, `spawnTurn`을 0으로 두고, 깊은 레이어의 `trigger_layerReached`에 `event_spawnVojnik`과 `event_radio`를 묶는다. 컷신도 같은 자리에 `event_runCutScene`으로 건다.

## 정할 것
- **5-1. 옆구리 피해 2:** 가) 넣음 (추천) / 나) 뺌. `FLANKDAMAGE`를 1로
- **5-2. 자동소총:** 가) 레이어의 모두 (추천) / 나) 한 명만

**임무 2의 난이도는 아직 안 돌려 봤다.** 스테이지가 있어야 잴 수 있다.

## 코드
> `patches/5_branch.patch`에 이 단계에서 바뀌는 것이 그림까지 모두 들어 있다. `code/5_branch/`에는 이 단계까지 끝난 스크립트가 있다. 새 함수는 옛 코드를 묶은 `"""`보다 **위에** 넣어야 켜진다.

### [camera.gd](code/5_branch/battle/battleClass/camera.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
const TURNDOT:float = -0.3
```

**통째로 바꿀 함수:** `setOrientation`
```gdscript
func setOrientation(Rb:Basis, Rwish:Vector3 = Vector3.ZERO)->void: ##Rwish는 보고 싶은 쪽. 안 주면 지금 보는 쪽
	var wish:Vector3 = Rwish if Rwish != Vector3.ZERO else -originalBasis.z
	wish.y = 0
	if wish.normalized().dot(-Rb.z) >= TURNDOT: ##90도 갈래에서는 0 근처라 부호만 보면 온 길을 되돌아봄
		basis = Rb
	else:
		basis = Rb
		basis.z *= -1
		basis.x *= -1
	originalBasis = basis
	rotate_object_local(Vector3.RIGHT, deg_to_rad(PITCHDEGREE))
```

### [subViewportAssembly.gd](code/5_branch/battle/battleClass/subViewportAssembly.gd)
**통째로 바꿀 함수:** `setCursor`, `_input`
```gdscript
func setCursor(Rl:layerClass, Rwish:Vector3 = Vector3.ZERO)->void:
	layerCursor = Rl
	camera.setReceivedPosition(Rl.position)
	camera.setOrientation(Rl.basis, Rwish)

func _input(event):
	var forward:bool = event.is_action_pressed("key_MW_up")
	var backward:bool = event.is_action_pressed("key_MW_down")
	if forward or backward:
		#var degree:float = camera.getZXMouseDegree()
		#if backward:
		#	degree += 180
		#var tgt:layerClass = layerCursor.getJunctionWith(degree)
		var tgt:layerClass
		if backward:
			tgt = raycast(true)
		else: tgt = raycast(false)
		if tgt != null:
			if backward == false:
				if abs(Utils.getZXDegree(camera, tgt, camera.basis * camera.STEPBACK)) <= 90:
					setCursor(tgt, tgt.position - layerCursor.position)
			else:
				if abs(Utils.getZXDegree(camera, tgt, camera.basis * camera.STEPBACK)) > 90:
					setCursor(tgt, layerCursor.position - tgt.position)
	if event.is_action_pressed("action_flip_camera"):
		camera.flip()
```

### [factionClass.gd](code/5_branch/battle/battleScenes/factionClass/factionClass.gd)
**새 함수:** `isPlayer`. 순서는 상관없습니다
```gdscript
func isPlayer()->bool:
	return get_tree().current_scene.manager.playerFaction == self
```

### [vojnikClass.gd](code/5_branch/battle/battleScenes/vojnikClass/vojnikClass.gd)
**지울 선언**
```gdscript
enum roles {SHOOTER, RUNNER} ##사격조, 도주조
```

**위쪽 변수 자리에 더할 것**
```gdscript
enum roles {SHOOTER, RUNNER, GUNNER} ##사격조, 도주조, 자동소총(레이어 전체를 훑음)
const FLANKDAMAGE:int = 2
const SWEEPROUNDS:int = 4
const SWEEPGAP:float = 0.12
```

**통째로 바꿀 함수:** `shoot`, `fire`
```gdscript
func shoot(Rtgt:vojnikClass, Rhit:bool)->void:
	shotThisTurn = true
	coverGauge = maxi(coverGauge - 1, 0)
	showShot(true)
	hitEffectClass.fire(getLayer(), self, Rtgt, Rhit)
	if Rhit:
		Rtgt.takeHit(getDamageTo(Rtgt))
	else:
		Rtgt.popText("빗나감")
	await wait(SHOTTIME)
	showShot(false)

func fire()->void:
	var tgt:vojnikClass = pickTarget()
	if tgt == null:
		popText("놓침")
		return
	if role == roles.GUNNER:
		await sweep(tgt)
		return
	await shoot(tgt, Global.Random.randf() < tgt.getHitChance(self))
```

**새 함수:** `getDamageTo`, `sweep`. 순서는 상관없습니다
```gdscript
func getDamageTo(Rtgt:vojnikClass)->int: ##아군이 엄폐 안 되는 쪽(옆, 뒤, 같은 레이어)에서 쏘면 두 배. 나눠 보낼 이유
	if faction.isPlayer() and not Rtgt.isCoveredFrom(getLayer()):
		return FLANKDAMAGE
	return 1

func sweep(Rtgt:vojnikClass)->void: ##자동소총. 고른 병력의 레이어에 있는 모두에게 한 번씩
	shotThisTurn = true
	showShot(true)
	var spot:layerClass = Rtgt.getLayer()
	var victims:Array[vojnikClass] = getTargets().filter(func(i): return i.getLayer() == spot)
	for i in SWEEPROUNDS:
		for j in victims:
			if is_instance_valid(j) and faction.hostile.any(func(f): return f.vojniks.has(j)):
				var hit:bool = i == SWEEPROUNDS - 1 and Global.Random.randf() < j.getHitChance(self) ##맞는 판정은 마지막에 한 번만
				hitEffectClass.fire(getLayer(), self, j, hit)
				if hit:
					j.takeHit(1)
		await wait(SWEEPGAP)
	showShot(false)
```

### [trigger_layerReached.gd](code/5_branch/events/battleTriggerClass/trigger_layerReached.gd)
**새 파일** (15줄). 위치는 `events/battleTriggerClass/trigger_layerReached.gd`
```gdscript
extends battleTriggerClass ##정해 둔 레이어에 누가 들어가면 발동. 증원, 무전, 컷신에 씀

@export var layers:Array[layerClass] ##이 가운데 하나라도
@export var byEnemy:bool = false ##끄면 아군, 켜면 적이 들어갔을 때

func check()->bool:
	var manager:battleManager = get_tree().current_scene.manager
	var factions:Array[factionClass] = [manager.playerFaction]
	if byEnemy:
		factions = manager.getEnemyFactions()
	for f in factions:
		for i in f.vojniks:
			if layers.has(i.getLayer()):
				return true
	return false
```
