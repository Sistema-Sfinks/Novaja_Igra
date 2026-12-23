# 6. BTR 지원
## 원리
> **결정(12/23): 고르고 내 턴이 끝날 때 쏜다.** 아래 설명과 코드는 고치기 전 초안이다.

정한 턴을 버티면 `БТР` 단추가 나타난다. 누르고 배치도에서 자리를 고르면, **다음 내 차례가 시작될 때** 그 레이어의 모두가 쓰러진다. 아군도 맞는다. 쏜 뒤 두 차례가 지나야 다시 부른다.

## 왜 이렇게
- **한 턴 늦게**: 바로 쏘면 누르기만 하면 되는 단추다. 늦으면 적의 예고를 보고 **어디 있을지** 맞혀야 한다.
- **배치도에서 고름**: 자리를 고르는 화면을 새로 만들지 않아도 된다.
- **예고보다 먼저 쏨**: 죽은 적이 예고에 끼지 않는다.

## 쓰이는 곳
`trigger_turnPassed` 하나에 `event_enableSupport`와 `event_radio`("내무군이다…")를 묶는다. 그 전에는 단추가 안 보이므로 임무 1에는 영향이 없다.

## 정할 것
- **6-1. 쏘는 때:** 가) 다음 내 차례 시작 (추천) / 나) 고르자마자. `DELAYED`를 끄면 된다

## 코드
> `patches/6_support.patch`에 이 단계에서 바뀌는 것이 그림까지 모두 들어 있다. `code/6_support/`에는 이 단계까지 끝난 스크립트가 있다. 새 함수는 옛 코드를 묶은 `"""`보다 **위에** 넣어야 켜진다.

**같이 들어가는 파일:** `supportKey.png`, `supportKeyDown.png` (`battle/battleScenes/battleInterface/hud/`)

### [battleHudClass.gd](code/6_support/battle/battleScenes/battleInterface/battleHudClass.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
const SUPPORTKEY:Rect2 = Rect2(927, 318, 97, 54) ##지원이 도착해야 보임
var supportKey:TextureButton
```

**통째로 바꿀 함수:** `setup`, `addKey`, `_process`, `drawLights`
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
	addKey(PAUSEKEY, "pauseKey", Rinterface._on_exit_pressed)
	tutorial = tutorialClass.new()
	add_child(tutorial) ##맨 위에
	tutorial.setup(self)

func addKey(Rrect:Rect2, Rname:String, Raction:Callable)->TextureButton: ##눌린 그림은 이름 뒤에 Down
	var key:TextureButton = TextureButton.new()
	key.texture_normal = getPiece(Rname)
	key.texture_pressed = getPiece(Rname + "Down")
	key.ignore_texture_size = true
	key.stretch_mode = TextureButton.STRETCH_SCALE
	key.focus_mode = Control.FOCUS_NONE
	key.pressed.connect(Raction)
	add_child(key)
	fitTo(key, Rrect)
	return key

func _process(delta:float)->void:
	if messageLeft > 0:
		messageLeft -= delta
		if messageLeft <= 0:
			message = ""
	refreshSupport()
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
	var line:String = getLine()
	lights.draw_string(HANGUL, Vector2(474, 558), line, HORIZONTAL_ALIGNMENT_LEFT, 360, 18, PRINT.darkened(0.25) if line == goal else PRINT)
```

**새 함수:** `callSupport`, `refreshSupport`, `getLine`. 순서는 상관없습니다
```gdscript
func callSupport()->void:
	manager.support.toggleAim()

func refreshSupport()->void:
	var support:supportClass = manager.support
	supportKey.visible = manager.pack != null and support != null and support.available
	if supportKey.visible:
		supportKey.disabled = not support.isReady()
		supportKey.modulate = Color(0.45, 0.45, 0.45) if supportKey.disabled else Color.WHITE

func getLine()->String: ##가운데 판에 지금 보일 한 줄
	if manager.support.aiming:
		return "쏠 곳을 배치도에서 고른다. 아군도 맞는다."
	if message != "":
		return message
	if manager.support.target != null:
		return "BTR이 겨누고 있다. 다음 차례에 쏜다."
	return goal
```

### [battleInterface.gd](code/6_support/battle/battleScenes/battleInterface/battleInterface.gd)
**통째로 바꿀 함수:** `makeMinimapWith`
```gdscript
func makeMinimapWith(Rcorr:corridorClass)->void:
	clearMinimap()
	minimap = minimapClass.new()
	hud.minimapSpot.add_child(minimap)
	minimap.setup(Rcorr, viewportAssembly)
	minimap.support = hud.manager.support
```

### [minimapClass.gd](code/6_support/battle/battleScenes/battleInterface/minimapClass.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
var support:supportClass ##BTR 지원. battleInterface가 넣어 줌
```

**통째로 바꿀 함수:** `_draw`, `_gui_input`
```gdscript
func _draw()->void:
	fit()
	var counts:Dictionary[layerClass, Dictionary] = {}
	for i in layers:
		counts[i] = countOf(i)
	for i in layers:
		for j in i.junctions:
			if layers.find(i) < layers.find(j) or not j.junctions.has(i):
				drawLink(i, j, counts)
	for i in layers:
		drawLayer(i, counts[i])
		if support != null and (support.target == i or support.aiming):
			drawSight(dotOf(i), support.aiming)

func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var layer:layerClass = layerAt(event.position)
		if support == null or not support.choose(layer): ##BTR이 쏠 곳을 고르는 중이 아니면 그쪽을 봄
			assembly.setCursor(layer)
		accept_event()
```

**새 함수:** `drawSight`. 순서는 상관없습니다
```gdscript
func drawSight(Rcenter:Vector2, Rchoosing:bool)->void: ##BTR이 쏠 곳. 네 모서리의 꺾쇠. 고르는 중에는 깜빡임
	var color:Color = LINE
	if Rchoosing:
		color.a = 0.35 if fmod(Time.get_ticks_msec() / 1000.0, 0.6) > 0.35 else 1.0
	for i in [Vector2(1, 1), Vector2(1, -1), Vector2(-1, 1), Vector2(-1, -1)]:
		var corner:Vector2 = Rcenter + i * (RADIUS + 6)
		stroke([corner - Vector2(i.x * 6, 0), corner, corner - Vector2(0, i.y * 6)], color)
```

### [battleManager.gd](code/6_support/battle/battleScenes/battleManager/battleManager.gd)
**위쪽 변수 자리에 더할 것**
```gdscript
var support:supportClass = null ##BTR 지원
```

**통째로 바꿀 함수:** `begin`, `rollTurn`, `finishTurn`
```gdscript
func begin(Rpack:battleClass)->void: ##battle.gd의 loadBattle이 부름
	pack = Rpack
	playerFaction = pack.factions[pack.playerFactionKey]
	phase = phases.PLAYER
	turnCount = 1
	if support == null:
		support = supportClass.new()
		add_child(support)
	support.setup(self)
	for i in playerFaction.vojniks:
		var gauge:coverGaugeClass = coverGaugeClass.new()
		i.add_child(gauge)
		gauge.setup(i)
	for i in getEnemyFactions():
		i.planTurn(turnCount)

func rollTurn()->void: ##"행동 종료" 버튼이 부름
	if isLocked():
		return
	select(null)
	support.aiming = false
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
	await support.startTurn() ##새로 나오는 적과 예고보다 먼저
	if pack == null:
		return
	for i in pack.factions.values():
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

### [supportClass.gd](code/6_support/battle/battleScenes/battleManager/supportClass.gd)
**새 파일** (68줄). 위치는 `battle/battleScenes/battleManager/supportClass.gd`
```gdscript
extends Node
class_name supportClass ##BTR 기관포 지원. 배치도에서 고른 레이어를 다음 내 차례가 시작될 때 쓸어버림

const COOLDOWN:int = 2 ##쏜 뒤 이만큼의 차례가 지나야 다시 부름
const DELAYED:bool = true ##끄면 고르자마자 쏨
const SHELLS:int = 10
const SHELLGAP:float = 0.07

signal S_fired(Rlayer:layerClass)

var manager:battleManager
var available:bool = false ##지원이 도착했나. event_enableSupport가 켬
var aiming:bool = false ##배치도에서 고르는 중
var target:layerClass = null ##쏘기로 한 곳
var coolLeft:int = 0

func setup(Rmanager:battleManager)->void:
	manager = Rmanager
	available = false
	aiming = false
	target = null
	coolLeft = 0

func isReady()->bool:
	return available and coolLeft == 0 and target == null

func toggleAim()->void: ##단추가 부름. 한 번 더 누르면 취소
	if manager.isLocked() or not isReady():
		return
	aiming = not aiming

func choose(Rlayer:layerClass)->bool: ##배치도가 부름. 고르는 중이 아니면 false
	if not aiming or manager.isLocked():
		return false
	aiming = false
	target = Rlayer
	if not DELAYED:
		fireNow()
	return true

func fireNow()->void:
	manager.busy = true
	await fire()
	if manager.pack == null: ##쏘는 도중에 전투가 끝남
		return
	manager.busy = false
	manager.refreshTints()

func startTurn()->void: ##내 차례가 시작될 때. 예고를 정하기 전에 불러야 죽은 적이 예고에 안 낌
	coolLeft = maxi(coolLeft - 1, 0)
	if target != null:
		await fire()

func fire()->void: ##지정한 레이어의 모두. 우리 편도 맞음
	var spot:layerClass = target
	target = null
	coolLeft = COOLDOWN
	S_fired.emit(spot)
	for i in SHELLS:
		var from:Vector3 = spot.global_position + spot.global_basis * Vector3(Global.Random.randf_range(-3, 3), 4, 30)
		var to:Vector3 = spot.global_position + spot.global_basis * Vector3(Global.Random.randf_range(-7, 7), Global.Random.randf_range(-5, 0), Global.Random.randf_range(-3, 3))
		hitEffectClass.shell(spot, from, to)
		await get_tree().create_timer(SHELLGAP).timeout
		if manager.pack == null:
			return
	for i in spot.covers:
		if i.slot != null:
			i.slot.takeHit(i.slot.hp)
```

### [hitEffectClass.gd](code/6_support/battle/battleScenes/effects/hitEffectClass.gd)
**새 함수:** `shell`. 순서는 상관없습니다
```gdscript
static func shell(Rparent:Node, Rfrom:Vector3, Rto:Vector3)->void:
	var effect:hitEffectClass = hitEffectClass.new()
	Rparent.add_child(effect)
	effect.drawTracer(Rfrom, Rto)
	effect.playFrames(DUSTS, Rto, 0.08)
	await effect.get_tree().create_timer(0.35).timeout
	if is_instance_valid(effect):
		effect.queue_free()
```

### [event_enableSupport.gd](code/6_support/events/battleEventClass/event_enableSupport.gd)
**새 파일** (4줄). 위치는 `events/battleEventClass/event_enableSupport.gd`
```gdscript
extends battleEventClass ##내무군 도착. 이때부터 BTR 단추가 나옴

func action()->void:
	get_tree().current_scene.manager.support.available = true
```
