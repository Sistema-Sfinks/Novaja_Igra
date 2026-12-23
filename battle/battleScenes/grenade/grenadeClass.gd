extends Node3D
class_name grenadeClass ##떨어진 F-1. 레이어 바닥에 있다가 내 차례가 끝나면 터져 그 레이어의 모두를 다치게 함

const DAMAGE:int = 2 ##엄폐를 무시함. 적과 아군을 가리지 않음
const PIXEL:float = 0.011
const FLOORY:float = -5.4
const FLIGHT:float = 0.55
const PICTURE:String = "res://battle/battleScenes/grenade/grenade.png" ##없으면 임시 도형
const BLASTS:Array[Texture2D] = [preload("res://battle/battleScenes/effects/blast1.png"), preload("res://battle/battleScenes/effects/blast2.png"), preload("res://battle/battleScenes/effects/blast3.png"), preload("res://battle/battleScenes/effects/blast4.png"), preload("res://battle/battleScenes/effects/blast5.png"), preload("res://battle/battleScenes/effects/blast6.png")]
const BLASTTIMES:Array[float] = [0.05, 0.08, 0.09, 0.1, 0.12, 0.12]
const BLASTFLOOR:float = 384 ##그림 가운데에서 바닥선까지

var sprite:Sprite3D
var time:float = 0

func setup()->void:
	sprite = makeSprite(1.5)
	add_child(sprite)

static func makeSprite(Rtall:float)->Sprite3D: ##실제보다 크게. 작으면 안 보임. 병력이 손에 든 것도 이것
	var made:Sprite3D = Sprite3D.new()
	made.texture = getPicture()
	made.pixel_size = Rtall / made.texture.get_height()
	made.offset.y = made.texture.get_height() / 2.0
	made.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	made.no_depth_test = true ##엄폐물 뒤에 떨어져도 보이게
	made.render_priority = 6
	return made

static var picture:Texture2D = null

static func getPicture()->Texture2D: ##도움말도 이것을 씀
	if picture == null:
		picture = load(PICTURE) if ResourceLoader.exists(PICTURE) else drawTemporary()
	return picture

static func drawTemporary()->ImageTexture: ##그림이 오기 전의 임시 F-1
	var image:Image = Image.create(28, 40, false, Image.FORMAT_RGBA8)
	for y in 40:
		for x in 28:
			var from:Vector2 = (Vector2(x, y) - Vector2(13.5, 25)) / Vector2(12, 14)
			if from.length() < 1:
				var groove:bool = x % 6 == 1 or y % 7 == 3
				image.set_pixel(x, y, Color8(44, 48, 32) if groove else Color8(82, 88, 58))
			elif y < 12 and absf(x - 14) < 4:
				image.set_pixel(x, y, Color8(150, 150, 146))
			elif x > 17 and x < 21 and y > 2 and y < 24:
				image.set_pixel(x, y, Color8(120, 122, 118))
	return ImageTexture.create_from_image(image)

func _process(delta:float)->void: ##곧 터진다는 뜻으로 붉게 깜빡임
	time += delta
	visible = faceCameraClass.canSee(getLayer())
	if sprite != null:
		sprite.modulate = Color.WHITE.lerp(Color(1.9, 0.5, 0.4), 0.5 + 0.5 * sin(time * 9.0))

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
	smoke.no_depth_test = true
	smoke.render_priority = 7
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
