extends Node3D
class_name grenadeClass ##떨어진 F-1. 레이어 바닥에 있다가 내 차례가 끝나면 터져 그 레이어의 모두를 다치게 함

const DAMAGE:int = 2 ##엄폐를 무시함. 적과 아군을 가리지 않음
const PIXEL:float = 0.011
const FLOORY:float = -5.4
const FLIGHT:float = 0.55
const LYING:Texture2D = preload("res://battle/battleScenes/grenade/grenade.png") ##바닥에 누운 것. 안전핀이 빠짐
const INHAND:Texture2D = preload("res://battle/battleScenes/grenade/grenade_hand.png") ##손에 든 것
const BLASTS:Array[Texture2D] = [preload("res://battle/battleScenes/effects/blast1.png"), preload("res://battle/battleScenes/effects/blast2.png"), preload("res://battle/battleScenes/effects/blast3.png"), preload("res://battle/battleScenes/effects/blast4.png"), preload("res://battle/battleScenes/effects/blast5.png"), preload("res://battle/battleScenes/effects/blast6.png")]
const BLASTTIMES:Array[float] = [0.05, 0.08, 0.09, 0.1, 0.12, 0.12]
const BLASTFLOOR:float = 384 ##그림 가운데에서 바닥선까지

var sprite:Sprite3D
var time:float = 0

func setup()->void:
	sprite = makeSprite(LYING, 0.95)
	add_child(sprite)

static func makeSprite(Rpicture:Texture2D, Rtall:float)->Sprite3D: ##실제보다 크게. 작으면 안 보임. 병력이 손에 든 것도 이것
	var made:Sprite3D = Sprite3D.new()
	made.texture = Rpicture
	made.pixel_size = Rtall / Rpicture.get_height()
	made.offset.y = Rpicture.get_height() / 2.0
	made.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	return made

func _process(delta:float)->void: ##곧 터진다는 뜻으로 붉게 깜빡임
	time += delta
	visible = faceCameraClass.canSee(getLayer())
	if sprite != null:
		sprite.modulate = Color.WHITE.lerp(Color(1.0, 0.72, 0.64), 0.5 + 0.5 * sin(time * 9.0))

func getLayer()->layerClass:
	return get_parent()

##던지거나 떨어뜨림. Rfrom은 손의 위치(월드)
static func throwTo(Rlayer:layerClass, Rfrom:Vector3)->grenadeClass:
	var grenade:grenadeClass = grenadeClass.new()
	Rlayer.add_child(grenade)
	grenade.setup()
	var spot:Vector3 = Vector3(Global.Random.randf_range(-2.4, 2.4), FLOORY, 2.5)
	var from:Vector3 = Rlayer.to_local(Rfrom)
	var high:float = maxf(from.y, spot.y) + 3.5
	grenade.position = from
	var tween:Tween = grenade.create_tween()
	tween.tween_method(func(t:float): grenade.position = from.lerp(spot, t) + Vector3(0, (high - lerpf(from.y, spot.y, 0.5)) * 4 * t * (1 - t), 0), 0.0, 1.0, FLIGHT)
	tween.tween_callback(soundClass.play.bind("land"))
	return grenade

func explode()->void:
	var layer:layerClass = getLayer()
	sprite.visible = false
	soundClass.play("blast")
	var smoke:Sprite3D = Sprite3D.new()
	smoke.pixel_size = PIXEL
	smoke.offset.y = BLASTFLOOR
	smoke.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	add_child(smoke)
	for i in BLASTS.size():
		smoke.texture = BLASTS[i]
		if i == 2: ##연기가 가장 클 때 다침
			for j in layer.covers:
				if j.slot != null:
					j.slot.takeHit(DAMAGE)
		await wait(BLASTTIMES[i])
	queue_free()

func wait(Rsec:float)->void: ##전투가 끝나 사라지면 같이 멈춤
	var tween:Tween = create_tween()
	tween.tween_interval(Rsec)
	await tween.finished
