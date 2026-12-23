# 8. 효과음
## 원리
`soundClass.play("shot")` 한 줄로 부른다. `assets/sounds/`에서 같은 이름의 wav를 찾고, 없으면 조용히 넘어간다.

## 왜 이렇게
- **이름으로 부름**: 진짜 녹음을 구하면 파일만 덮어쓰면 된다.
- **같은 소리는 0.045초 안에 하나만**: 자동소총이나 BTR이 한꺼번에 울려 찢어지지 않는다.
- **높낮이를 조금씩 바꿈**: 같은 소리가 반복돼도 덜 기계 같다.

| 이름 | 때 | 이름 | 때 |
|---|---|---|---|
| `key` | 단추 | `fall` | 쓰러짐 |
| `shot` | 사격 | `radio` | 무전 |
| `hit` / `miss` | 명중 / 빗나감 | `cannon` | BTR |
| `step` | 이동 | `turn` | 내 차례 |

## 정할 것
- **8-1. 지금 들어 있는 소리:** 가) 내가 합성한 임시 소리 9개를 넣고 나중에 바꿈 (추천) / 나) 소리 파일은 빼고 코드만. **나는 소리를 들을 수 없어 길이와 크기만 확인했다.** 직접 들어 보셔야 한다.

## 코드
> `patches/8_sound.patch`에 이 단계에서 바뀌는 것이 그림까지 모두 들어 있다. `code/8_sound/`에는 이 단계까지 끝난 스크립트가 있다. 새 함수는 옛 코드를 묶은 `"""`보다 **위에** 넣어야 켜진다.

**같이 들어가는 파일:** `cannon.wav`, `fall.wav`, `hit.wav`, `key.wav`, `miss.wav`, `radio.wav`, `shot.wav`, `step.wav`, `turn.wav` (`assets/sounds/`)

### [battleHudClass.gd](code/8_sound/battle/battleScenes/battleInterface/battleHudClass.gd)
**통째로 바꿀 함수:** `say`, `addKey`
```gdscript
func say(Rtext:String, Rseconds:float)->void:
	message = Rtext
	soundClass.play("radio")
	messageLeft = Rseconds

func addKey(Rrect:Rect2, Rname:String, Raction:Callable)->TextureButton: ##눌린 그림은 이름 뒤에 Down
	var key:TextureButton = TextureButton.new()
	key.texture_normal = getPiece(Rname)
	key.texture_pressed = getPiece(Rname + "Down")
	key.ignore_texture_size = true
	key.stretch_mode = TextureButton.STRETCH_SCALE
	key.focus_mode = Control.FOCUS_NONE
	key.pressed.connect(Raction)
	key.button_down.connect(soundClass.play.bind("key"))
	add_child(key)
	fitTo(key, Rrect)
	return key
```

### [battleManager.gd](code/8_sound/battle/battleScenes/battleManager/battleManager.gd)
**통째로 바꿀 함수:** `finishTurn`
```gdscript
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
	soundClass.play("turn")
	refreshTints()
	S_turnStarted.emit(turnCount)
```

### [chaseClass.gd](code/8_sound/battle/battleScenes/chase/chaseClass.gd)
**통째로 바꿀 함수:** `setup`, `play`, `_process`
```gdscript
func setup(Rhud:battleHudClass, Rdistance:float, Rcovers:int)->void:
	hud = Rhud
	distance = Rdistance
	shownDistance = Rdistance
	coverLeft = Rcovers
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP ##밑의 전투가 눌리지 않게
	clip_contents = true
	var left:float = 0
	var row:Control = Control.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	for i in KEYS:
		var picture:Texture2D = hud.getPiece(i[0])
		var key:TextureButton = TextureButton.new()
		key.texture_normal = picture
		key.texture_pressed = hud.getPiece(i[0] + "Down")
		key.ignore_texture_size = true
		key.stretch_mode = TextureButton.STRETCH_SCALE
		key.focus_mode = Control.FOCUS_NONE
		key.size = picture.get_size() / 2
		key.position.x = left
		key.pressed.connect(choose.bind(i[1]))
		key.button_down.connect(soundClass.play.bind("key"))
		row.add_child(key)
		keys[i[1]] = key
		left += key.size.x + (28 if i[1] == moves.RIGHT else 4)
	row.position = Vector2(576 - left / 2, KEYSY)
	aim()

func play(Rmove:moves, Rhit:bool)->void:
	var tween:Tween = create_tween()
	tween.set_parallel()
	tween.tween_property(self, "shownLane", float(lane), MOVETIME * 0.5).set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "shownDistance", distance, MOVETIME).set_trans(Tween.TRANS_SINE)
	if Rmove == moves.COVER:
		covering = MOVETIME * 0.7
	else:
		tracers = MOVETIME * 0.6
		tracerLane = aimedLane
	if Rhit:
		shake = 1
		soundClass.play("hit")
	await tween.finished

func _process(delta:float)->void:
	rolled = fmod(rolled + delta * 2.2, 1.0)
	shake = move_toward(shake, 0, delta * 1.6)
	tracers = maxf(tracers - delta, 0)
	covering = maxf(covering - delta, 0)
	for i in keys:
		keys[i].disabled = not canChoose(i)
		keys[i].modulate = Color(0.45, 0.45, 0.45) if keys[i].disabled and not busy else Color.WHITE
	if not over and fmod(tracers + covering, 0.12) > 0.05: ##총알 줄이 보이는 동안
		soundClass.play("shot")
	queue_redraw()
```

### [hitEffectClass.gd](code/8_sound/battle/battleScenes/effects/hitEffectClass.gd)
**통째로 바꿀 함수:** `fire`, `shell`
```gdscript
static func fire(Rparent:Node, Rshooter:Node3D, Rtarget:Node3D, Rhit:bool)->void:
	var effect:hitEffectClass = hitEffectClass.new()
	Rparent.add_child(effect)
	var from:Vector3 = Rshooter.global_position + Rshooter.global_basis * MUZZLE
	var to:Vector3 = Rtarget.global_position + Vector3(0, CHEST, 0)
	if not Rhit:
		var way:Vector3 = from.direction_to(to)
		var side:float = 1 if Global.Random.randf() < 0.5 else -1
		to += way.cross(Vector3.UP).normalized() * side * Global.Random.randf_range(1.0, 1.5) + way * 4
	soundClass.play("shot")
	soundClass.play("hit" if Rhit else "miss")
	effect.playFrames(FLASHES, from, 0.03)
	effect.drawTracer(from, to)
	if not Rhit:
		effect.playFrames(DUSTS, to, 0.06)
	await effect.get_tree().create_timer(0.3).timeout
	if is_instance_valid(effect):
		effect.queue_free()

static func shell(Rparent:Node, Rfrom:Vector3, Rto:Vector3)->void:
	var effect:hitEffectClass = hitEffectClass.new()
	Rparent.add_child(effect)
	soundClass.play("cannon")
	effect.drawTracer(Rfrom, Rto)
	effect.playFrames(DUSTS, Rto, 0.08)
	await effect.get_tree().create_timer(0.35).timeout
	if is_instance_valid(effect):
		effect.queue_free()
```

### [soundClass.gd](code/8_sound/battle/battleScenes/effects/soundClass.gd)
**새 파일** (20줄). 위치는 `battle/battleScenes/effects/soundClass.gd`
```gdscript
extends Object
class_name soundClass ##효과음. soundClass.play("shot")처럼 어디서나 한 줄로 부름

const FOLDER:String = "res://assets/sounds/"
const SAMEGAP:int = 45 ##같은 소리가 이 시간(ms) 안에 겹치면 하나만. 자동소총, BTR 때문

static var lastPlayed:Dictionary[String, int]

static func play(Rname:String)->void: ##파일이 없으면 조용히 넘어감
	var path:String = FOLDER + Rname + ".wav"
	var now:int = Time.get_ticks_msec()
	if not ResourceLoader.exists(path) or now - lastPlayed.get(Rname, -SAMEGAP) < SAMEGAP:
		return
	lastPlayed[Rname] = now
	var player:AudioStreamPlayer = AudioStreamPlayer.new()
	player.stream = load(path)
	player.pitch_scale = randf_range(0.94, 1.06) ##매번 똑같이 들리지 않게
	player.finished.connect(player.queue_free)
	Global.add_child(player) ##전투가 끝나도 소리는 끝까지 남
	player.play()
```

### [vojnikClass.gd](code/8_sound/battle/battleScenes/vojnikClass/vojnikClass.gd)
**통째로 바꿀 함수:** `moveTo`, `fall`
```gdscript
func moveTo(Rcv:coverClass)->void:
	var from:Vector3 = position
	if settle(Rcv) == false:
		return
	movedThisTurn = true
	soundClass.play("step")
	var to:Vector3 = position
	position = from
	var tween:Tween = create_tween()
	tween.tween_property(self, "position", to, MOVETIME)
	await tween.finished

func fall()->void: ##쓰러짐. 규칙에서는 바로 빠지고, 그림만 잠깐 남아 넘어짐
	soundClass.play("fall")
	remove_child(visual)
	getLayer().add_child(visual)
	visual.global_transform = global_transform
	visual.area.collision_layer = 0 ##쓰러지는 그림은 안 눌리게
	var tween:Tween = visual.create_tween()
	tween.tween_property(visual, "rotation_degrees:z", 80.0, FALLTIME).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(visual.queue_free)
	leave()
```
