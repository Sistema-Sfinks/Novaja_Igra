extends Node3D
class_name grenadeClass ##떨어진 F-1. 레이어 바닥에 있다가 내 차례가 끝나면 터져 그 레이어의 모두를 다치게 함

const DAMAGE:int = 2 ##엄폐를 무시함. 적과 아군을 가리지 않음
const PIXEL:float = 0.011
const FLOORY:float = -5.4
const FLIGHT:float = 0.7
const SIZE:float = 0.55 ##긴 쪽의 길이. 병력 키가 5.3
const LYING:Texture2D = preload("res://battle/battleScenes/grenade/grenade.png") ##바닥에 누운 것. 안전핀이 빠짐
const INHAND:Texture2D = preload("res://battle/battleScenes/grenade/grenade_hand.png") ##손에 든 것
const BLASTS:Array[Texture2D] = [preload("res://battle/battleScenes/effects/blast1.png"), preload("res://battle/battleScenes/effects/blast2.png"), preload("res://battle/battleScenes/effects/blast3.png"), preload("res://battle/battleScenes/effects/blast4.png"), preload("res://battle/battleScenes/effects/blast5.png"), preload("res://battle/battleScenes/effects/blast6.png")]
const BLASTTIMES:Array[float] = [0.05, 0.08, 0.09, 0.1, 0.12, 0.12]
const BLASTFLOOR:float = 384 ##그림 가운데에서 바닥선까지

var sprite:Sprite3D
var lane:int = -1 ##달리는 차 앞에 떨어진 것의 차선. 0보다 작으면 보통 수류탄

func setup()->void:
	sprite = makeSprite(LYING, SIZE)
	sprite.billboard = BaseMaterial3D.BILLBOARD_DISABLED ##구르는 것이 보이게 직접 돌림
	sprite.offset.y = 0
	sprite.position.y = SIZE * 0.45
	add_child(sprite)

static func makeSprite(Rpicture:Texture2D, Rtall:float)->Sprite3D: ##실제보다 크게. 작으면 안 보임. 병력이 손에 든 것도 이것
	var made:Sprite3D = Sprite3D.new()
	made.texture = Rpicture
	made.pixel_size = Rtall / Rpicture.get_height()
	made.offset.y = Rpicture.get_height() / 2.0
	made.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	return made

func _process(_delta:float)->void: ##어디 있는지는 hudGuideClass가 화면에 표시함
	visible = faceCameraClass.canSee(getLayer())
	if faceCameraClass.getLook() != Vector3.ZERO:
		rotation.y = faceCameraClass.getYaw(self, faceCameraClass.getLook(), false)

func getLayer()->layerClass:
	return get_parent()

##던지거나 떨어뜨림. Rfrom은 손의 위치(월드)
static func throwTo(Rlayer:layerClass, Rfrom:Vector3, Rspot:Vector3 = Vector3.INF)->grenadeClass: ##Rspot은 떨어질 곳(레이어 기준). 비우면 가운데쯤
	var grenade:grenadeClass = grenadeClass.new()
	Rlayer.add_child(grenade)
	grenade.setup()
	var spot:Vector3 = Vector3(Global.Random.randf_range(-2.4, 2.4), FLOORY, 2.5)
	if Rspot != Vector3.INF:
		spot = Rspot
	var from:Vector3 = Rlayer.to_local(Rfrom)
	var rise:float = maxf(1.2, from.distance_to(spot) * 0.16) ##멀리 던질수록 높이
	grenade.position = from
	var tween:Tween = grenade.create_tween()
	var way:Vector3 = (spot - from) * Vector3(1, 0, 1)
	var turn:float = -1.0 if randf() < 0.5 else 1.0
	var first:Vector3 = spot - way.normalized() * 1.5 ##여기 먼저 떨어져 두 번 튀고 구름
	tween.tween_method(func(t:float): grenade.position = from.lerp(first, t) + Vector3(0, rise * 4 * t * (1 - t), 0), 0.0, 1.0, FLIGHT)
	tween.parallel().tween_property(grenade.sprite, "rotation:z", turn * TAU * 1.6, FLIGHT)
	tween.tween_callback(soundClass.play.bind("land"))
	var begin:Vector3 = first
	for i in [[0.55, 0.7, 0.24], [0.85, 0.22, 0.14], [1.0, 0.0, 0.3]]: ##어디까지, 얼마나 튀며, 몇 초
		var end:Vector3 = first.lerp(spot, i[0])
		var start:Vector3 = begin
		tween.tween_method(func(t:float): grenade.position = start.lerp(end, t) + Vector3(0, i[1] * 4 * t * (1 - t), 0), 0.0, 1.0, i[2])
		tween.parallel().tween_property(grenade.sprite, "rotation:z", turn * 1.9 * (1.0 - i[0] * 0.6), i[2]).as_relative()
		begin = end
	return grenade

func rollIn(Rride:jeepCoverClass)->void: ##차가 달리는 만큼 차 쪽으로 굴러옴
	reparent(Rride.getLayer())
	var tween:Tween = create_tween()
	tween.tween_property(self, "position:z", Rride.position.z - 1.2, 0.5)
	tween.parallel().tween_property(sprite, "rotation:z", TAU * 1.5, 0.5).as_relative()
	await tween.finished

func getHurt()->Array: ##다칠 사람의 자리. 차 앞에 떨어진 것은 같은 차선에 있을 때만
	if lane < 0:
		return getLayer().covers
	return getLayer().covers.filter(func(i): return i is jeepCoverClass and i.lane == lane and i.isAboard()).reduce(func(sum, i): return sum + i.seats, [])

func explode()->void:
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
			for j in getHurt():
				if j.slot != null:
					j.slot.takeHit(DAMAGE)
		await wait(BLASTTIMES[i])
	queue_free()

func wait(Rsec:float)->void: ##전투가 끝나 사라지면 같이 멈춤
	var tween:Tween = create_tween()
	tween.tween_interval(Rsec)
	await tween.finished
