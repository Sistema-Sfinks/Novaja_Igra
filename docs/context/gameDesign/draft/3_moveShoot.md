# 3. 이동, 사격, 쓰러짐

## 원리
- **이동**: 앉히기(`settle`)를 부르면 자리는 바로 바뀐다. 그림만 옛 자리에서 새 자리로 0.3초 동안 미끄러뜨린다. 규칙은 이미 끝났고 화면만 따라가는 것이라, 중간에 꼬이지 않는다.
- **사격**: 1단계의 표로 "사거리 안이고 길이 곧은가"를 본다. 내 사격은 늘 맞고 피해는 1이다.
- **쓰러짐**: 엄폐물 비우기 → 세력 목록에서 빼기 → 사라지기. 목록에서 빠지므로 이미 있는 전멸 트리거가 그대로 켜진다.

## 왜 이렇게
- **`canMoveTo` / `moveTo`처럼 물어보기와 하기를 나눔**: 물어보기는 색을 칠할 때도 쓰고 적도 쓴다.
- **`leave` 하나**: 쓰러짐과 도주가 하는 일이 같다.
- **`busy`**: 움직이는 도중에 또 누르면 두 행동이 겹친다. 끝날 때까지 클릭을 안 받는다.
- **`wait`를 tween으로**: 기다리는 중에 병력이 사라지면 tween도 같이 멈춘다. `create_timer`는 사라진 병력을 깨우려다 오류를 낸다.
- **이름이 `takeHit`인 이유**: 켜져 있는 `weaponClass.attack`이 `takeDamage(부위, 피해)`를 부르고 있어서 같은 이름을 쓰면 오류가 난다.
- **그림 네 장**: `vojnikClass.tscn`에 `idleback` 같은 값이 이미 지정돼 있다. 같은 이름의 변수를 되살리니 씬을 안 고쳐도 된다.

## 쓰이는 곳
색: 고른 병력은 노랑, 쏠 수 있는 적은 빨강, 갈 수 있는 엄폐물은 파랑, 행동을 마친 아군은 회색. 이동과 사격 함수는 4단계에서 적도 똑같이 쓴다.

## 인스펙터에서 할 일
조장은 `maxHp` 4, `fireRange` 3. 적은 기본값(2, 2) 그대로.

## 정한 것 (12/23)
- **3-1. 어디에 두나:** 가) `vojnikClass` (**결정**) / 나) `IVojnikProperty`와 `IVojnikHPProperty`. 나)는 만들어 두신 구조에 맞지만 부위별 체력까지 살려야 해서 오래 걸린다. 부위별 체력과 `healthInspector`는 보류. `healthInspector`는 지금도 숨겨져 있어 건드릴 것이 없다.
- **3-2. 같은 레이어 안에서 옮기기:** 가) 됨 (**결정**) / 나) 옆 레이어로만. 나)는 `canMoveTo`의 `<= 1`을 `== 1`로 바꾼다.

## 코드
> 통째로 바꿀 때는 `code/3_moveShoot/`에 이 단계까지 끝난 파일이 있습니다. 60cdddc 뒤로 그 파일을 고치셨으면 아래처럼 함수별로 붙이세요. 새 함수는 옛 코드를 묶은 `"""`보다 **위에** 넣어야 켜집니다.

### [battleInterface.gd](code/3_moveShoot/battle/battleScenes/battleInterface/battleInterface.gd)
**통째로 바꿀 함수:** `clearCutScene`
```gdscript
func clearCutScene()->void:
	for i in cutScenes: ##끝난 컷신은 스스로 사라지므로 남은 것만 치움
		if is_instance_valid(cutScenes[i]):
			cutScenes[i].queue_free()
	cutScenes.clear()
```

### [battleManager.gd](code/3_moveShoot/battle/battleScenes/battleManager/battleManager.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
const TARGETTINT:Color = Color(1.0, 0.55, 0.5)
const MOVABLETINT:Color = Color(0.6, 0.8, 1.0)
const DONETINT:Color = Color(0.6, 0.6, 0.6)
var busy:bool = false ##움직이거나 쏘는 중에는 클릭을 안 받음
```

**통째로 바꿀 함수:** `finish`, `onVojnikClicked`, `onCoverClicked`, `select`, `refreshTints`
```gdscript
func finish()->void: ##battle.gd의 unloadBattle이 부름
	selected = null
	busy = false ##쏘는 도중에 전투가 끝나면 true로 남기 때문
	pack = null

func onVojnikClicked(Rvojnik:vojnikClass)->void:
	if busy:
		return
	if Rvojnik.faction == playerFaction:
		select(Rvojnik)
	elif selected != null and not selected.acted:
		if selected.canShoot(Rvojnik):
			orderShoot(selected, Rvojnik)
		else:
			Rvojnik.popText("못 쏨")

func onCoverClicked(Rcover:coverClass)->void:
	if busy or selected == null or selected.acted:
		return
	if selected.canMoveTo(Rcover):
		orderMove(selected, Rcover)

func select(Rvojnik:vojnikClass)->void:
	if busy:
		return
	selected = Rvojnik
	refreshTints()

func refreshTints()->void:
	var active:bool = selected != null and not selected.acted
	for f in pack.factions.values():
		for i in f.vojniks:
			var color:Color = Color.WHITE
			if f == playerFaction:
				if i == selected:
					color = SELECTEDTINT
				elif i.acted:
					color = DONETINT
			elif active and selected.canShoot(i):
				color = TARGETTINT
			i.visual.setTint(color)
	for l in pack.corridor.layers.values():
		for c in l.covers:
			c.visual.setTint(MOVABLETINT if active and selected.canMoveTo(c) else Color.WHITE)
```

**새 함수:** `orderMove`, `orderShoot`. 순서는 상관없습니다
```gdscript
func orderMove(Rvojnik:vojnikClass, Rcover:coverClass)->void:
	busy = true
	Rvojnik.acted = true
	await Rvojnik.moveTo(Rcover)
	busy = false
	refreshTints()

func orderShoot(Rvojnik:vojnikClass, Rtgt:vojnikClass)->void:
	busy = true
	Rvojnik.acted = true
	await Rvojnik.shoot(Rtgt, true) ##내 사격은 항상 맞음
	busy = false
	refreshTints()
```

### [vojnikClass.gd](code/3_moveShoot/battle/battleScenes/vojnikClass/vojnikClass.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
@export var maxHp:int = 2
@export var fireRange:int = 2 ##칸
@export var idleback:Texture2D ##이 넷은 vojnikClass.tscn에 이미 지정돼 있음
@export var idlefront:Texture2D
@export var shotback:Texture2D
@export var shotfront:Texture2D
const MOVETIME:float = 0.3
const SHOTTIME:float = 0.35
const TEXTSCENE:PackedScene = preload("res://battle/battleScenes/damageIndicator/damageIndicator.tscn")
var hp:int
var acted:bool = false ##이번 턴에 행동했나
var movedThisTurn:bool = false
var shotThisTurn:bool = false
```

**통째로 바꿀 함수:** `settle`
```gdscript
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
	position = cover.global_position + basis*Vector3(0,0,0.3)
	return true
```

**새 함수:** `_ready`, `canMoveTo`, `canShoot`, `moveTo`, `shoot`, `takeHit`, `leave`, `showShot`, `popText`, `wait`. 순서는 상관없습니다
```gdscript
func _ready()->void:
	hp = maxHp

func canMoveTo(Rcv:coverClass)->bool:
	return Rcv.slot == null and getLayer().distances.get(Rcv.getLayer(), 99) <= 1

func canShoot(Rtgt:vojnikClass)->bool:
	var from:layerClass = getLayer()
	var to:layerClass = Rtgt.getLayer()
	return from.distances.get(to, 99) <= fireRange and from.straights[to]

func moveTo(Rcv:coverClass)->void:
	var from:Vector3 = position
	if settle(Rcv) == false:
		return
	movedThisTurn = true
	var to:Vector3 = position
	position = from
	var tween:Tween = create_tween()
	tween.tween_property(self, "position", to, MOVETIME)
	await tween.finished

func shoot(Rtgt:vojnikClass, Rhit:bool)->void:
	shotThisTurn = true
	showShot(true)
	if Rhit:
		Rtgt.takeHit(1)
	else:
		Rtgt.popText("빗나감")
	await wait(SHOTTIME)
	showShot(false)

func takeHit(Ramt:int)->void:
	hp -= Ramt
	popText("-" + str(Ramt))
	if hp <= 0:
		leave()

func leave()->void: ##쓰러짐, 탈출이 함께 씀
	if cover.slot == self:
		cover.slot = null
	faction.vojniks.erase(self)
	queue_free()

func showShot(Rshooting:bool)->void:
	if Rshooting:
		visual.setTextures(shotback, shotfront)
	else:
		visual.setTextures(idleback, idlefront)

func popText(Rs:String)->void:
	var label:damageIndicator = TEXTSCENE.instantiate()
	getLayer().add_child(label) ##내가 사라져도 글은 남게 레이어에 붙임
	label.global_position = global_position + Vector3(0, 5, 0)
	label.setText(Rs)
	label.startTimer()

func wait(Rsec:float)->void: ##내가 사라지면 tween도 같이 멈춰서 오류가 안 남
	var tween:Tween = create_tween()
	tween.tween_interval(Rsec)
	await tween.finished
```

### [visualizer.gd](code/3_moveShoot/battle/visualizer.gd)
**새 함수:** `setTextures`. 순서는 상관없습니다
```gdscript
func setTextures(Rback:Texture2D, Rfront:Texture2D)->void:
	back.texture = Rback
	front.texture = Rfront
```
